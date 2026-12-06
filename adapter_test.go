package compliance_test

import (
	"context"
	"errors"
	"os"
	"path/filepath"
	"sync"
	"time"

	. "github.com/onsi/ginkgo/v2"
	. "github.com/onsi/gomega"

	"github.com/larsartmann/go-compliance"
)

var _ = Describe("V1ReportToEvidence", func() {
	It("re-derives every state of the real producer fixture identically", func() {
		_, report := loadGoldenFixture()
		evidence := compliance.V1ReportToEvidence(report, 0)

		Expect(evidence).To(HaveLen(len(report.Repos)))

		// The producer derived states at document generation time with its
		// own staleAfter; re-deriving from the normalized evidence under
		// the same conditions must reproduce every single state - the
		// strongest compatibility assertion available.
		generatedAt := compliance.ParseWireTime(report.GeneratedAt)
		staleAfter, err := time.ParseDuration(report.StaleAfter)
		Expect(err).NotTo(HaveOccurred())

		for i, row := range report.Repos {
			Expect(compliance.DeriveState(evidence[i], generatedAt, staleAfter).String()).
				To(Equal(row.State), "repo %s: re-derived state diverges from producer state", row.Repo)
		}
	})

	It("truncates worst steps to the requested limit", func() {
		_, report := loadGoldenFixture()
		evidence := compliance.V1ReportToEvidence(report, 1)

		for _, record := range evidence {
			if len(record.WorstSteps) > 0 {
				Expect(record.WorstSteps).To(HaveLen(1))
			}
		}
	})
})

var _ = Describe("FileSource", func() {
	var dir string

	BeforeEach(func() {
		var err error

		dir, err = os.MkdirTemp("", "compliance-filesource-*")
		Expect(err).NotTo(HaveOccurred())
		DeferCleanup(func() { _ = os.RemoveAll(dir) })
	})

	It("reads the piped document and normalizes it", func() {
		data, report := loadGoldenFixture()
		path := filepath.Join(dir, "compliance.json")
		Expect(os.WriteFile(path, data, 0o644)).To(Succeed())

		evidence, err := compliance.NewFileSource(path).QueryEvidence(
			context.Background(), time.Time{}, 0, "")
		Expect(err).NotTo(HaveOccurred())
		Expect(evidence).To(HaveLen(len(report.Repos)))
	})

	It("names itself file, and the buildflow preset buildflow", func() {
		Expect(compliance.NewFileSource("x").Name().Get()).To(Equal("file"))
		Expect(compliance.NewBuildFlowFileSource().Name().Get()).To(Equal("buildflow"))
		Expect(compliance.NewBuildFlowFileSource().Path()).To(Equal(compliance.DefaultEvidenceFile))
	})

	It("errors with guidance when the file does not exist yet", func() {
		_, err := compliance.NewFileSource(filepath.Join(dir, "absent.json")).QueryEvidence(
			context.Background(), time.Time{}, 0, "")
		Expect(err).To(MatchError(compliance.ErrIO))
		Expect(err.Error()).To(ContainSubstring("does not exist yet"))
	})

	It("rejects a corrupted document", func() {
		path := filepath.Join(dir, "corrupt.json")
		Expect(os.WriteFile(path, []byte("{nope"), 0o644)).To(Succeed())

		_, err := compliance.NewFileSource(path).QueryEvidence(context.Background(), time.Time{}, 0, "")
		Expect(err).To(MatchError(compliance.ErrParse))
	})

	It("backs off repeated reads of a missing file", func() {
		path := filepath.Join(dir, "absent.json")
		source := compliance.NewFileSource(path).WithMissingBackoff(100 * time.Millisecond)

		_, err := source.QueryEvidence(context.Background(), time.Time{}, 0, "")
		Expect(err).To(MatchError(compliance.ErrIO))

		By("planting a corrupt document inside the backoff window")
		Expect(os.WriteFile(path, []byte("{nope"), 0o644)).To(Succeed())

		_, err = source.QueryEvidence(context.Background(), time.Time{}, 0, "")
		Expect(err).To(MatchError(compliance.ErrIO),
			"the cached miss must still be served (a parse error would prove the disk was consulted)")

		By("consulting the file again once the TTL expires")
		time.Sleep(200 * time.Millisecond)

		data, report := loadGoldenFixture()
		Expect(os.WriteFile(path, data, 0o644)).To(Succeed())

		evidence, err := source.QueryEvidence(context.Background(), time.Time{}, 0, "")
		Expect(err).NotTo(HaveOccurred())
		Expect(evidence).To(HaveLen(len(report.Repos)))
	})
})

func inlineV1Document(repo string) []byte {
	now := time.Date(2026, time.November, 17, 12, 0, 0, 0, time.UTC)
	evidence := []compliance.RepoEvidence{{
		Repo:           compliance.NewRepoName(repo),
		Runs:           3,
		LastRunAt:      now,
		LastRunVerdict: compliance.VerdictPassed,
	}}

	data, err := compliance.MarshalV1(compliance.BuildV1Report(
		evidence, now.Add(-time.Hour), compliance.DefaultStaleAfter, "spec", now))
	Expect(err).NotTo(HaveOccurred())

	return data
}

func readSource(source *compliance.FileSource) ([]compliance.RepoEvidence, error) {
	return source.QueryEvidence(context.Background(), time.Time{}, 0, "")
}

var _ = Describe("FileSource missing-file backoff window", func() {
	const (
		ttl         = 400 * time.Millisecond
		twiceTheTTL = 2 * ttl
	)

	var (
		dir    string
		path   string
		source *compliance.FileSource
	)

	BeforeEach(func() {
		var err error

		dir, err = os.MkdirTemp("", "compliance-backoff-*")
		Expect(err).NotTo(HaveOccurred())
		DeferCleanup(func() { _ = os.RemoveAll(dir) })

		path = filepath.Join(dir, "compliance.json")
		source = compliance.NewFileSource(path).WithMissingBackoff(ttl)
	})

	It("anchors the window to the last recorded miss and lets it expire at miss+TTL", func() {
		By("a miss inside the window is served from the cache")

		_, first := readSource(source)
		_, second := readSource(source)
		Expect(second).To(BeIdenticalTo(first), "the second read must return the remembered miss")

		By("the window expires at the recorded miss plus the TTL")
		time.Sleep(twiceTheTTL)

		_, third := readSource(source)
		Expect(third).To(MatchError(compliance.ErrIO))
		Expect(third).NotTo(BeIdenticalTo(first), "the expired miss must not be served again")

		By("a re-record moves the window forward")

		_, fourth := readSource(source)
		Expect(fourth).To(BeIdenticalTo(third), "the fresh miss starts a new window")

		By("a hit neither extends nor clears the window")
		time.Sleep(twiceTheTTL)
		Expect(os.WriteFile(path, inlineV1Document("repo-window"), 0o644)).To(Succeed())

		evidence, err := readSource(source)
		Expect(err).NotTo(HaveOccurred())
		Expect(evidence).To(HaveLen(1))

		Expect(os.Remove(path)).To(Succeed())

		_, fifth := readSource(source)
		Expect(fifth).To(MatchError(compliance.ErrIO))
		Expect(fifth).NotTo(BeIdenticalTo(third),
			"the hit must not stretch the old window over the next miss")
	})

	DescribeTable("a TTL of zero or less caches nothing",
		func(noCache time.Duration) {
			source := compliance.NewFileSource(path).WithMissingBackoff(noCache)

			By("every read of the missing file consults the disk")

			_, first := readSource(source)
			_, second := readSource(source)
			Expect(second).To(MatchError(compliance.ErrIO))
			Expect(second).NotTo(BeIdenticalTo(first), "no miss may be remembered")

			By("the first evidence shows with no delay")
			Expect(os.WriteFile(path, inlineV1Document("repo-zero"), 0o644)).To(Succeed())

			evidence, err := readSource(source)
			Expect(err).NotTo(HaveOccurred())
			Expect(evidence).To(HaveLen(1))
			Expect(evidence[0].Repo.Get()).To(Equal("repo-zero"))
		},
		Entry("zero, the default", time.Duration(0)),
		Entry("negative", -time.Second),
	)

	It("serves the remembered miss without touching disk until the TTL expires", func() {
		_, first := readSource(source)
		Expect(first).To(MatchError(compliance.ErrIO))

		By("planting a corrupt document inside the window")
		Expect(os.WriteFile(path, []byte("{nope"), 0o644)).To(Succeed())

		_, cached := readSource(source)
		Expect(cached).To(BeIdenticalTo(first),
			"a parse error here would prove the disk was consulted inside the TTL")

		By("surfacing the decode error once the window has expired")
		time.Sleep(twiceTheTTL)

		_, corrupt := readSource(source)
		Expect(corrupt).To(MatchError(compliance.ErrParse))

		By("seeing a document written in between")
		Expect(os.WriteFile(path, inlineV1Document("repo-hermetic"), 0o644)).To(Succeed())

		evidence, err := readSource(source)
		Expect(err).NotTo(HaveOccurred())
		Expect(evidence).To(HaveLen(1))
		Expect(evidence[0].Repo.Get()).To(Equal("repo-hermetic"))
	})

	It("stays consistent under concurrent readers while the file flips", func() {
		const (
			readers      = 16
			readsPerGoro = 50
			flipPhases   = 12
			flipEvery    = 10 * time.Millisecond
		)

		source := compliance.NewFileSource(path).WithMissingBackoff(10 * time.Millisecond)
		data := inlineV1Document("repo-race")

		type tally struct {
			hits   int
			misses int
		}

		started := make(chan struct{})
		results := make(chan tally, readers)
		panics := make(chan any, readers)
		flipped := make(chan struct{})

		go func() {
			defer close(flipped)

			present := false

			for range flipPhases {
				time.Sleep(flipEvery)

				if present {
					_ = os.Remove(path)
				} else {
					_ = os.WriteFile(path, data, 0o644)
				}

				present = !present
			}
		}()

		var group sync.WaitGroup

		for range readers {
			group.Go(func() {
				defer func() { panics <- recover() }()

				local := tally{}

				<-started

				for count := 0; ; count++ {
					done := false

					select {
					case <-flipped:
						done = true
					default:
					}

					if done && count >= readsPerGoro {
						break
					}

					evidence, err := readSource(source)

					switch {
					case err == nil:
						for _, record := range evidence {
							if record.Repo.Get() != "repo-race" {
								panic("decoded a foreign repository: " + record.Repo.Get())
							}
						}

						local.hits++
					case errors.Is(err, compliance.ErrIO), errors.Is(err, compliance.ErrParse):
						local.misses++
					default:
						panic("unexpected error: " + err.Error())
					}

					time.Sleep(time.Millisecond)
				}

				results <- local
			})
		}

		close(started)
		group.Wait()

		total := tally{}

		for range readers {
			local := <-results
			total.hits += local.hits
			total.misses += local.misses
		}

		close(panics)

		for recovered := range panics {
			Expect(recovered).To(BeNil(), "a reader panicked")
		}

		Expect(total.hits + total.misses).To(BeNumerically(">=", readers*readsPerGoro))
		Expect(total.hits).To(BeNumerically(">", 0), "the file was never observed present")
		Expect(total.misses).To(BeNumerically(">", 0), "the file was never observed absent")
	})
})

var _ = Describe("CommandSource", func() {
	var dir string

	BeforeEach(func() {
		var err error

		dir, err = os.MkdirTemp("", "compliance-cmdsource-*")
		Expect(err).NotTo(HaveOccurred())
		DeferCleanup(func() { _ = os.RemoveAll(dir) })
	})

	fixturePath := func() string {
		data, _ := loadGoldenFixture()
		path := filepath.Join(dir, "fixture.json")
		Expect(os.WriteFile(path, data, 0o644)).To(Succeed())

		return path
	}

	It("spawns the producer and decodes its stdout", func() {
		evidence, err := compliance.NewCommandSource("cat", fixturePath()).QueryEvidence(
			context.Background(), time.Time{}, 0, "")
		Expect(err).NotTo(HaveOccurred())
		Expect(evidence).To(HaveLen(341))
	})

	It("maps the window onto producer flags", func() {
		argsPath := filepath.Join(dir, "args.txt")

		script := "printf '%s\\n' \"$@\" > " + argsPath + "; cat " + fixturePath()
		source := compliance.NewCommandSource("sh", "-c", script, "sh")

		_, err := source.QueryEvidence(context.Background(),
			time.Now().Add(-7*24*time.Hour), 5, "samber-linter")
		Expect(err).NotTo(HaveOccurred())

		raw, err := os.ReadFile(argsPath)
		Expect(err).NotTo(HaveOccurred())
		Expect(string(raw)).To(ContainSubstring("--since"))
		Expect(string(raw)).To(ContainSubstring("168h0m0s"))
		Expect(string(raw)).To(ContainSubstring("--worst-steps"))
		Expect(string(raw)).To(ContainSubstring("5"))
		Expect(string(raw)).To(ContainSubstring("--step"))
		Expect(string(raw)).To(ContainSubstring("samber-linter"))
	})

	It("wraps producer failures with stderr context", func() {
		_, err := compliance.NewCommandSource("sh", "-c", "echo boom >&2; exit 3").QueryEvidence(
			context.Background(), time.Time{}, 0, "")
		Expect(err).To(MatchError(compliance.ErrIO))
		Expect(err.Error()).To(ContainSubstring("boom"))
		Expect(err.Error()).To(ContainSubstring("stderr"))
	})

	It("names itself after the command binary", func() {
		Expect(compliance.NewCommandSource("/usr/local/bin/buildflow", "compliance", "--json").
			Name().Get()).To(Equal("buildflow"))
		Expect(compliance.NewBuildFlowCommandSource().Name().Get()).To(Equal("buildflow"))
	})

	It("rejects producer output with a foreign schema", func() {
		path := filepath.Join(dir, "v2.json")
		Expect(os.WriteFile(path, []byte(`{"schema_version":2,"repos":[]}`), 0o644)).To(Succeed())

		_, err := compliance.NewCommandSource("cat", path).QueryEvidence(
			context.Background(), time.Time{}, 0, "")
		Expect(err).To(MatchError(compliance.ErrUnsupportedSchema))
	})
})
