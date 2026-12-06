package compliance_test

import (
	"context"
	"errors"
	"fmt"
	"os"
	"time"

	"github.com/larsartmann/go-compliance"
)

// ExampleFileSource_WithMissingBackoff shows the zero-value rule: without a backoff
// (ttl <= 0) nothing is cached, so a missing file is reported on every
// read and the first evidence shows with no delay once the producer
// writes the document.
func ExampleFileSource_WithMissingBackoff() {
	dir, _ := os.MkdirTemp("", "compliance-example-*")
	defer func() { _ = os.RemoveAll(dir) }()

	path := dir + "/compliance.json"
	source := compliance.NewFileSource(path).WithMissingBackoff(0)

	_, err := source.QueryEvidence(context.Background(), time.Time{}, 0, "")
	fmt.Println("before:", errors.Is(err, compliance.ErrIO))

	now := time.Date(2026, time.November, 17, 12, 0, 0, 0, time.UTC)
	report := compliance.BuildV1Report([]compliance.RepoEvidence{{
		Repo:           compliance.NewRepoName("my-repo"),
		Runs:           2,
		LastRunAt:      now,
		LastRunVerdict: compliance.VerdictPassed,
	}}, now.Add(-time.Hour), compliance.DefaultStaleAfter, "v1.4.2", now)

	data, _ := compliance.MarshalV1(report)
	_ = os.WriteFile(path, data, 0o644)

	evidence, err := source.QueryEvidence(context.Background(), time.Time{}, 0, "")
	fmt.Println("after:", err, "repos:", len(evidence), evidence[0].Repo.Get())

	// Output:
	// before: true
	// after: <nil> repos: 1 my-repo
}
