// screenshot.mjs drives a headless chromium over the DevTools protocol and
// captures the compliance dashboard in four views: light, dark, just-wide
// (768px), and a narrow phone-width viewport. Every view lands as a viewport
// PNG plus a full-page PNG and one row in dom-truth.json. Failed requests,
// console errors, and uncaught page exceptions are written to
// console-errors.json and fail the run. Beyond the pictures it measures what
// a string test cannot see: text and control contrast per theme (WCAG AA), a
// fleet table that scrolls inside its box under a pinned column header, with
// a scroll shadow while rows follow and none at the fleet's end, while the
// page itself stays still, and a keyboard pass over the chips and the theme
// toggle.
//
// Usage: node scripts/screenshot.mjs <url> <outDir>
// Environment: CHROMIUM_BIN (chromium binary path), SETTLE_MS (default 2500).
import { spawn } from "node:child_process";
import { mkdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { join } from "node:path";

const [url, outDir] = process.argv.slice(2);
if (!url || !outDir) {
	console.error("usage: node scripts/screenshot.mjs <url> <outDir>");
	process.exit(2);
}

const settleMs = Number(process.env.SETTLE_MS || 2500);
const chromiumBin = process.env.CHROMIUM_BIN || "chromium";
const maxCaptureCssPx = 16000;
const profileDir = join(outDir, "chromium-profile");

// Every view names the layout its container width must produce: the fleet
// table keeps its columns inside a scroll box ("wide"), or stacks its rows
// and lets the page scroll ("stacked"). The container query breaks at 40rem
// of container width; the page gutter adds 2rem below 640px and 3rem from
// there up, so 768px is the narrowest common viewport above the breakpoint.
const views = [
	{ name: "dashboard-light", width: 1440, height: 900, scale: 1, scheme: "light", layout: "wide" },
	{ name: "dashboard-dark", width: 1440, height: 900, scale: 1, scheme: "dark", layout: "wide" },
	{
		name: "dashboard-just-wide",
		width: 768,
		height: 900,
		scale: 1,
		scheme: "light",
		layout: "wide",
	},
	{
		name: "dashboard-narrow",
		width: 390,
		height: 844,
		scale: 2,
		scheme: "light",
		layout: "stacked",
	},
];

const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

// Key events carry the character they type, or Chromium performs no default
// action: Enter activates a button only with "\r" on keyDown, Space only with
// " " on keyUp (a Space keyDown that carries text scrolls the page).
const keyText = { Enter: ["\r", ""], " ": ["", " "] };
const keyCodes = { Tab: 9, Enter: 13, " ": 32 };

mkdirSync(outDir, { recursive: true });
rmSync(profileDir, { recursive: true, force: true, maxRetries: 20, retryDelay: 100 });

const chrome = spawn(
	chromiumBin,
	[
		"--headless=new",
		"--no-sandbox",
		"--disable-gpu",
		"--disable-dev-shm-usage",
		"--hide-scrollbars",
		// A fresh profile is not an empty one on a managed host: policy
		// force-installs extensions into every profile, and their content
		// scripts inject into the measured page (a passkey helper threw an
		// exception into the console-error gate on 2026-11-28).
		"--disable-extensions",
		`--user-data-dir=${profileDir}`,
		"--remote-debugging-port=0",
		"about:blank",
	],
	{ stdio: ["ignore", "ignore", "pipe"] },
);
const chromeStderr = [];
chrome.stderr.on("data", (chunk) => chromeStderr.push(String(chunk)));

const pageErrors = [];
const browserNoise = [];
let ws = null;
let nextID = 1;
const pending = new Map();

function handleMessage(message) {
	const msg = JSON.parse(message.data);
	if (msg.id && pending.has(msg.id)) {
		const { resolve, reject } = pending.get(msg.id);
		pending.delete(msg.id);
		if (msg.error) reject(new Error(msg.error.message));
		else resolve(msg.result);
		return;
	}
	if (msg.method === "Network.responseReceived" && msg.params.response.status >= 400) {
		pageErrors.push(`${msg.params.response.status} ${msg.params.response.url}`);
		return;
	}
	if (
		msg.method === "Network.loadingFailed" &&
		!msg.params.canceled &&
		msg.params.errorText !== "net::ERR_ABORTED"
	) {
		pageErrors.push(`request failed: ${msg.params.errorText}`);
		return;
	}
	if (msg.method === "Runtime.exceptionThrown") {
		const details = msg.params.exceptionDetails;
		const text = `exception ${details.url ?? ""}:${details.lineNumber ?? 0} ${details.exception?.description ?? details.text}`;
		// An extension's content script runs in an isolated world of the page,
		// out of the page's reach: its failures are the browser's, not the page's.
		if ((details.url ?? "").startsWith("chrome-extension://")) browserNoise.push(text);
		else pageErrors.push(text);
		return;
	}
	if (msg.method === "Runtime.consoleAPICalled" && msg.params.type === "error") {
		pageErrors.push(
			`console.error ${msg.params.args.map((arg) => arg.value ?? arg.description ?? "").join(" ")}`,
		);
		return;
	}
	if (msg.method === "Log.entryAdded" && msg.params.entry.level === "error") {
		const text = `${msg.params.entry.source}: ${msg.params.entry.text}`;
		// Chromium's own extension-channel chatter, not the page's.
		if (/^other: Unchecked runtime\.lastError/.test(text)) browserNoise.push(text);
		else if (msg.params.entry.source !== "network") pageErrors.push(text);
	}
}

function send(method, params = {}, sessionId) {
	const id = nextID++;
	return new Promise((resolve, reject) => {
		pending.set(id, { resolve, reject });
		ws.send(JSON.stringify({ id, method, params, sessionId }));
	});
}

async function evaluate(expression, sessionId) {
	const result = await send("Runtime.evaluate", { expression, returnByValue: true }, sessionId);
	return result.result.value;
}

async function readDevToolsEndpoint() {
	const deadline = Date.now() + 30000;
	while (Date.now() < deadline) {
		try {
			const [port, path] = readFileSync(join(profileDir, "DevToolsActivePort"), "utf8").split("\n");
			if (port && path) return { port, path };
		} catch {
			// chromium has not written the endpoint file yet
		}
		await sleep(200);
	}
	throw new Error(
		`chromium published no DevTools endpoint within 30s: ${chromeStderr.join("").slice(-800)}`,
	);
}

async function waitForPage(sessionId) {
	const deadline = Date.now() + 30000;
	while (Date.now() < deadline) {
		if ((await evaluate("document.readyState", sessionId)) === "complete") return;
		await sleep(100);
	}
	throw new Error("page did not reach readyState complete within 30s");
}

// capture writes one viewport PNG. Capturing beyond the viewport resets
// every inner scroll box to the top, so a picture of a scrolled box must
// ask for the plain viewport (beyondViewport false).
async function capture(sessionId, name, clip, beyondViewport = true) {
	const shot = await send(
		"Page.captureScreenshot",
		{
			format: "png",
			captureBeyondViewport: beyondViewport,
			clip: { ...clip, x: 0, y: 0, scale: 1 },
		},
		sessionId,
	);
	writeFileSync(join(outDir, `${name}.png`), Buffer.from(shot.data, "base64"));
}

async function shutdownChrome() {
	if (ws) ws.close();
	const exited = new Promise((resolve) => chrome.once("exit", resolve));
	chrome.kill("SIGKILL");
	await Promise.race([exited, sleep(5000)]);
	rmSync(profileDir, { recursive: true, force: true, maxRetries: 20, retryDelay: 100 });
}

const truthExpression = `JSON.stringify({
	dark: document.documentElement.classList.contains("dark"),
	title: document.title,
	rows: document.querySelectorAll("#fleet-rows tr[data-repo]").length,
	visibleRows: [...document.querySelectorAll("#fleet-rows tr[data-repo]")].filter((row) => getComputedStyle(row).display !== "none").length,
	visibleStates: [...document.querySelectorAll("#fleet-rows tr[data-repo]")].filter((row) => getComputedStyle(row).display !== "none").reduce((counts, row) => { const state = row.children[1]?.textContent?.trim() ?? ""; counts[state] = (counts[state] ?? 0) + 1; return counts; }, {}),
	statCards: [...document.querySelectorAll("#fleet-summary [role=group] button")].map((chip) => chip.innerText.replace(/\\s+/g, " ").trim()),
	pressedChips: [...document.querySelectorAll("#fleet-summary [role=group] button")].filter((chip) => chip.getAttribute("aria-pressed") === "true").map((chip) => chip.innerText.trim().split(/\\s+/)[0]),
	pressedChipHighlighted: [...document.querySelectorAll("#fleet-summary [role=group] button")].some((chip) => chip.getAttribute("aria-pressed") === "true" && chip.classList.contains("bg-accent-600") && chip.classList.contains("text-white")),
	headline: (document.querySelector("#fleet-summary p")?.innerText ?? "").replace(/\\s+/g, " ").trim(),
	barLabel: document.querySelector("#fleet-summary [role=img]")?.getAttribute("aria-label") ?? "",
	favicon: document.querySelector("link[rel~='icon']")?.getAttribute("href") ?? "",
	rowDisplay: getComputedStyle(document.querySelector("#fleet-rows tr[data-repo]") ?? document.querySelector("#fleet-rows")).display,
	tableDisplay: getComputedStyle(document.querySelector("#fleet-region table").closest("[data-show]")).display,
	emptyMessages: [...document.querySelectorAll("#fleet-region .text-center")].filter((el) => el.getClientRects().length > 0).map((el) => el.textContent.trim()),
	findingsCells: [...document.querySelectorAll("#fleet-rows tr[data-repo]")].filter((row) => (row.children[2]?.textContent ?? "").includes("finding")).length,
	viewportWidth: window.innerWidth,
	viewportHeight: window.innerHeight,
	scrollWidth: document.documentElement.scrollWidth,
	pageHeight: document.documentElement.scrollHeight,
	theadDisplay: getComputedStyle(document.querySelector("#fleet-region thead")).display,
	headerSticky: getComputedStyle(document.querySelector("#fleet-region thead")).position === "sticky",
	tableScrolls: (() => { const box = document.querySelector("#fleet-region .fleet-table")?.parentElement; return box ? box.scrollHeight > box.clientHeight : false; })(),
	// tableOverflows: the table is taller than the height limit the stylesheet
	// gives its box (no limit, or no table, reads false). A box scrolls exactly
	// when its table overflows; anything else is a layout defect.
	tableOverflows: (() => { const table = document.querySelector("#fleet-region .fleet-table"); const box = table?.parentElement; if (!table || !box) return false; const limit = Number.parseFloat(getComputedStyle(box).maxHeight); return Number.isFinite(limit) && table.getBoundingClientRect().height > limit; })(),
	pageScrolls: document.documentElement.scrollHeight > window.innerHeight,
})`;

// In-page contrast measurement: every color is resolved through a 1x1
// canvas (Tailwind v4 emits oklch), translucent backgrounds and opacities
// are composited over the nearest opaque ancestor and, below that, the
// canvas; the WCAG ratio is computed from the relative luminance. Each named
// target reports the first match's ratio; a missing element reports null.
const contrastExpression = `JSON.stringify((() => {
	const canvas = document.createElement("canvas");
	canvas.width = canvas.height = 1;
	const ctx = canvas.getContext("2d", { willReadFrequently: true });
	const rgba = (color) => {
		ctx.clearRect(0, 0, 1, 1);
		ctx.fillStyle = color;
		ctx.fillRect(0, 0, 1, 1);
		const [r, g, b, a] = ctx.getImageData(0, 0, 1, 1).data;
		return [r, g, b, a / 255];
	};
	const over = (top, bottom) => [0, 1, 2].map((i) => top[i] * top[3] + bottom[i] * (1 - top[3]));
	// Below the last painted layer sits the canvas: the browser's default,
	// white or its dark color under color-scheme: dark, never plain white.
	const canvasColor = () => {
		const probe = document.createElement("span");
		probe.style.color = "Canvas";
		document.body.appendChild(probe);
		const color = getComputedStyle(probe).color;
		probe.remove();

		return rgba(color);
	};
	const background = (el) => {
		const layers = [];
		for (let node = el; node; node = node.parentElement) {
			const layer = rgba(getComputedStyle(node).backgroundColor);
			if (layer[3] === 0) continue;
			layers.push(layer);
			if (layer[3] === 1) break;
		}
		let base = canvasColor();
		for (const layer of layers.reverse()) base = over([...layer.slice(0, 3), layer[3]], base);
		return base;
	};
	const opacity = (el) => {
		let product = 1;
		for (let node = el; node; node = node.parentElement) product *= Number(getComputedStyle(node).opacity);
		return product;
	};
	const luminance = ([r, g, b]) => {
		const f = (v) => {
			v /= 255;
			return v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4;
		};
		return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b);
	};
	const hex = (rgb) => "#" + rgb.slice(0, 3).map((channel) => Math.round(channel).toString(16).padStart(2, "0")).join("");
	// measure returns the WCAG ratio of an element's color over its painted
	// background. Text needs 4.5:1, or 3:1 when large; the icon of a control
	// (ui) needs 3:1 (WCAG 1.4.11). foreground and background are the two
	// composited colors the ratio was computed from.
	const measure = (el, ui = false) => {
		if (!el) return null;
		const style = getComputedStyle(el);
		const bg = background(el);
		const raw = rgba(style.color);
		const alpha = raw[3] * opacity(el);
		const fg = over([raw[0], raw[1], raw[2], alpha], bg);
		const l1 = luminance(fg);
		const l2 = luminance(bg);
		const size = Number.parseFloat(style.fontSize);
		const weight = Number(style.fontWeight);
		const large = size >= 24 || (size >= 18.66 && weight >= 700);
		const ratio = (Math.max(l1, l2) + 0.05) / (Math.min(l1, l2) + 0.05);
		return { ratio: Math.round(ratio * 100) / 100, size, large, required: ui || large ? 3 : 4.5, text: (el.textContent ?? "").trim().slice(0, 40), foreground: hex(fg), background: hex(bg) };
	};
	const badge = (label) => {
		for (const row of document.querySelectorAll("#fleet-rows tr[data-repo]")) {
			const cell = row.children[1];
			if ((cell?.textContent ?? "").trim() === label) return cell.querySelector("span");
		}
		return null;
	};
	const targets = [
		["headline words", document.querySelector("#fleet-summary p span:not([class])")],
		["headline figure", document.querySelector("#fleet-summary p span[class]")],
		["chip selected", document.querySelector('#fleet-summary [role=group] button[aria-pressed="true"]')],
		["chip selected count", document.querySelector('#fleet-summary [role=group] button[aria-pressed="true"] span')],
		["chip unselected", document.querySelector('#fleet-summary [role=group] button[aria-pressed="false"]')],
		["chip unselected count", document.querySelector('#fleet-summary [role=group] button[aria-pressed="false"] span')],
		["badge failing", badge("failing")],
		["badge stale", badge("stale")],
		["badge never-covered", badge("never-covered")],
		["badge compliant", badge("compliant")],
		["column header", document.querySelector("#fleet-region thead th")],
		["repo name", document.querySelector("#fleet-rows tr[data-repo] td:nth-child(1)")],
		["findings", document.querySelector("#fleet-rows tr[data-repo] td:nth-child(3) span")],
		["last run", document.querySelector("#fleet-rows tr[data-repo] td:nth-child(4) time")],
		["rendered status", document.querySelector("#rendered-status time")],
		["theme toggle icon", [...document.querySelectorAll("[data-theme-toggle] svg")].find((icon) => getComputedStyle(icon).display !== "none") ?? null, true],
	];
	return Object.fromEntries(targets.map(([name, el, ui]) => [name, measure(el, ui)]));
})())`;

// The keyboard pass: Tab reaches the chips and the theme toggle, Enter
// activates them, and the focused chip shows a focus ring.
const keyboardExpression = `JSON.stringify((() => {
	const el = document.activeElement;
	const active = () => {
		if (!el || el === document.body) return "body";
		return el.tagName.toLowerCase() + ":" + (el.getAttribute("aria-label") ?? el.textContent ?? "").trim().replace(/\\s+/g, " ").slice(0, 30);
	};
	const outline = el ? getComputedStyle(el).outlineStyle + " " + getComputedStyle(el).outlineWidth : "";
	return { active: active(), focusVisible: el?.matches?.(":focus-visible") ?? false, outline, dark: document.documentElement.classList.contains("dark"), toggleChecked: document.querySelector("[data-theme-toggle]")?.getAttribute("aria-checked") ?? null };
})())`;

const truth = [];
const filterChecks = [];
const scrolled = [];
const contrast = [];
let keyboard = null;
let fatal = null;

const clickChip = async (label, sessionId) => {
	await evaluate(
		`(() => { const chip = [...document.querySelectorAll("#fleet-summary [role=group] button")].find((button) => button.innerText.trim().startsWith(${JSON.stringify(label)})); if (!chip) throw new Error("no chip labelled ${label}"); chip.click(); })()`,
		sessionId,
	);
	await sleep(500);

	return { clicked: label, ...JSON.parse(await evaluate(truthExpression, sessionId)) };
};

const press = async (key, sessionId) => {
	const [down, up] = keyText[key] ?? ["", ""];
	const base = {
		key,
		code: key === " " ? "Space" : key,
		windowsVirtualKeyCode: keyCodes[key],
		nativeVirtualKeyCode: keyCodes[key],
	};
	await send("Input.dispatchKeyEvent", { type: "keyDown", ...base, text: down }, sessionId);
	await send("Input.dispatchKeyEvent", { type: "keyUp", ...base, text: up }, sessionId);
	await sleep(150);
};

// tabUntil presses Tab until the active element's description starts with
// want, or stops after max presses; it returns every stop it passed.
const tabUntil = async (want, sessionId, max = 14) => {
	const stops = [];
	for (let i = 0; i < max; i++) {
		const state = JSON.parse(await evaluate(keyboardExpression, sessionId));
		if (state.active.startsWith(want)) return { reached: true, stops, state };
		await press("Tab", sessionId);
		stops.push(JSON.parse(await evaluate(keyboardExpression, sessionId)).active);
	}
	const state = JSON.parse(await evaluate(keyboardExpression, sessionId));

	return { reached: state.active.startsWith(want), stops, state };
};

// keyboardPass drives the chips and the theme toggle with the keyboard
// alone: Tab reaches a chip and Enter selects it; Tab reaches the next chip
// and Space selects that one; Tab reaches the theme toggle, Enter flips the
// theme and Space flips it back. Every focused control must show its focus
// ring, and the toggle's aria-checked must follow the theme at every step.
// It ends in the theme it started with.
const keyboardPass = async (sessionId) => {
	await evaluate("document.activeElement?.blur?.()", sessionId);
	const chip = await tabUntil("button:Failing", sessionId);
	if (!chip.reached) return { reached: false, stops: chip.stops };
	await press("Enter", sessionId);
	const afterChip = JSON.parse(await evaluate(truthExpression, sessionId));
	const nextChip = await tabUntil("button:Stale", sessionId);
	if (!nextChip.reached) return { reached: false, stops: nextChip.stops, chipActivated: afterChip };
	await press(" ", sessionId);
	const afterSpace = JSON.parse(await evaluate(truthExpression, sessionId));
	const toggle = await tabUntil("button:Toggle dark mode", sessionId);
	if (!toggle.reached)
		return {
			reached: false,
			stops: toggle.stops,
			chipActivated: afterChip,
			spaceActivated: afterSpace,
		};
	const themeBefore = JSON.parse(await evaluate(keyboardExpression, sessionId));
	await press("Enter", sessionId);
	const themeAfterEnter = JSON.parse(await evaluate(keyboardExpression, sessionId));
	await press(" ", sessionId);
	const themeAfterSpace = JSON.parse(await evaluate(keyboardExpression, sessionId));
	const darkTrail = [themeBefore.dark, themeAfterEnter.dark, themeAfterSpace.dark];
	const ariaTrail = [
		themeBefore.toggleChecked,
		themeAfterEnter.toggleChecked,
		themeAfterSpace.toggleChecked,
	];

	return {
		reached: true,
		stopsToChip: chip.stops,
		chipFocusVisible: chip.state.focusVisible,
		chipOutline: chip.state.outline,
		chipActivated: afterChip,
		stopsToNextChip: nextChip.stops,
		spaceActivated: afterSpace,
		stopsToToggle: toggle.stops,
		toggleFocusVisible: toggle.state.focusVisible,
		toggleOutline: toggle.state.outline,
		themeToggled:
			themeAfterEnter.dark !== themeBefore.dark && themeAfterSpace.dark === themeBefore.dark,
		toggleAriaTracksTheme: ariaTrail.every((checked, step) => checked === String(darkTrail[step])),
		darkTrail,
		ariaTrail,
	};
};

// fleetTableScrollState reports how far the fleet table's box is scrolled,
// how far the header row sits from the box's top edge (an offset of 0 means
// the sticky header stayed pinned over the rows), and whether the box's
// scroll shadow is showing (1) or hidden (0).
const fleetTableScrollState = async (sessionId) =>
	evaluate(
		`(() => {
			const box = document.querySelector("#fleet-region .fleet-table").parentElement;
			const head = box.querySelector("thead");
			return {
				scrollTop: box.scrollTop,
				headerPinOffset: Math.abs(head.getBoundingClientRect().top - box.getBoundingClientRect().top - box.clientTop),
				scrollShadow: Number(getComputedStyle(box, "::after").opacity),
			};
		})()`,
		sessionId,
	);

// scrollFleetTable scrolls the fleet table's box by up to 1400px.
const scrollFleetTable = async (sessionId) => {
	await evaluate(
		`(() => { const box = document.querySelector("#fleet-region .fleet-table").parentElement; box.scrollTop = Math.min(1400, box.scrollHeight - box.clientHeight); })()`,
		sessionId,
	);
	await sleep(300);
};

// scrollFleetTableToEnd scrolls the fleet table's box to its last row.
const scrollFleetTableToEnd = async (sessionId) => {
	await evaluate(
		`(() => { const box = document.querySelector("#fleet-region .fleet-table").parentElement; box.scrollTop = box.scrollHeight; })()`,
		sessionId,
	);
	await sleep(300);
};

try {
	const { port, path } = await readDevToolsEndpoint();
	ws = new WebSocket(`ws://127.0.0.1:${port}${path}`);
	ws.onmessage = handleMessage;
	await new Promise((resolve, reject) => {
		ws.onopen = resolve;
		ws.onerror = () => reject(new Error("DevTools websocket connect failed"));
	});

	for (const view of views) {
		const { targetId } = await send("Target.createTarget", { url: "about:blank" });
		const { sessionId } = await send("Target.attachToTarget", { targetId, flatten: true });

		await send("Page.enable", {}, sessionId);
		await send("Runtime.enable", {}, sessionId);
		await send("Log.enable", {}, sessionId);
		await send("Network.enable", {}, sessionId);
		await send(
			"Emulation.setDeviceMetricsOverride",
			{ width: view.width, height: view.height, deviceScaleFactor: view.scale, mobile: false },
			sessionId,
		);
		await send(
			"Emulation.setEmulatedMedia",
			{ features: [{ name: "prefers-color-scheme", value: view.scheme }] },
			sessionId,
		);

		// Every view starts from a fresh origin storage: the theme toggle
		// stores the user's choice in localStorage, and the pre-paint theme
		// script lets a stored choice outrank the emulated color scheme.
		await send(
			"Storage.clearDataForOrigin",
			{ origin: new URL(url).origin, storageTypes: "local_storage" },
			sessionId,
		);

		await send("Page.navigate", { url }, sessionId);
		await waitForPage(sessionId);
		await sleep(settleMs);

		const facts = JSON.parse(await evaluate(truthExpression, sessionId));
		const fullHeight = Math.min(facts.pageHeight, maxCaptureCssPx / view.scale);

		await capture(sessionId, view.name, { width: view.width, height: view.height });
		await capture(sessionId, `${view.name}-full`, { width: view.width, height: fullHeight });
		truth.push({ view: view.name, scheme: view.scheme, layout: view.layout, ...facts });
		contrast.push({
			view: view.name,
			scheme: view.scheme,
			...JSON.parse(await evaluate(contrastExpression, sessionId)),
		});

		if (facts.tableScrolls) {
			await scrollFleetTable(sessionId);
			await capture(
				sessionId,
				`${view.name}-scrolled`,
				{ width: view.width, height: view.height },
				false,
			);
			// Measured after the capture, so the numbers describe the picture.
			scrolled.push({ view: view.name, ...(await fleetTableScrollState(sessionId)) });
			// The shadow must vanish at the last row: the fleet ends where the
			// box stops scrolling, whatever the height of that last row.
			await scrollFleetTableToEnd(sessionId);
			const atEnd = await fleetTableScrollState(sessionId);
			Object.assign(scrolled[scrolled.length - 1], {
				endScrollTop: atEnd.scrollTop,
				scrollShadowAtEnd: atEnd.scrollShadow,
			});
			await evaluate(
				'document.querySelector("#fleet-region .fleet-table").parentElement.scrollTop = 0',
				sessionId,
			);
		}

		if (view.name === "dashboard-light") {
			filterChecks.push(await clickChip("Stale", sessionId));
			await capture(sessionId, "dashboard-light-stale", { width: view.width, height: view.height });
			filterChecks.push(await clickChip("Failing", sessionId));
			await capture(sessionId, "dashboard-light-failing", {
				width: view.width,
				height: view.height,
			});
			filterChecks.push(await clickChip("All", sessionId));
			keyboard = await keyboardPass(sessionId);
		}

		await send("Target.closeTarget", { targetId });
	}
} catch (error) {
	fatal = error;
} finally {
	await shutdownChrome();
}

writeFileSync(
	join(outDir, "dom-truth.json"),
	`${JSON.stringify({ views: truth, filterChecks, scrolled }, null, 2)}\n`,
);
writeFileSync(
	join(outDir, "contrast.json"),
	`${JSON.stringify({ contrast, keyboard }, null, 2)}\n`,
);
writeFileSync(
	join(outDir, "console-errors.json"),
	`${JSON.stringify({ pageErrors, browserNoise }, null, 2)}\n`,
);

for (const entry of truth) {
	console.log(
		`${entry.view}: dark=${entry.dark} rows=${entry.rows} visible=${entry.visibleRows} rowDisplay=${entry.rowDisplay} pressed=[${entry.pressedChips}] highlighted=${entry.pressedChipHighlighted} ` +
			`headline="${entry.headline}" chips=[${entry.statCards.join(" | ")}] bar="${entry.barLabel}" favicon=${entry.favicon} ` +
			`width=${entry.viewportWidth} scrollWidth=${entry.scrollWidth} pageHeight=${entry.pageHeight} thead=${entry.theadDisplay} sticky=${entry.headerSticky} tableScrolls=${entry.tableScrolls} tableOverflows=${entry.tableOverflows} pageScrolls=${entry.pageScrolls}`,
	);
}

for (const entry of scrolled) {
	console.log(
		`scrolled ${entry.view}: scrollTop=${entry.scrollTop} headerPinOffset=${entry.headerPinOffset} scrollShadow=${entry.scrollShadow}->${entry.scrollShadowAtEnd}`,
	);
}

if (keyboard) {
	console.log(
		`keyboard: reached=${keyboard.reached} chipFocusVisible=${keyboard.chipFocusVisible} chipOutline="${keyboard.chipOutline}" chipPressed=[${keyboard.chipActivated?.pressedChips ?? ""}] spacePressed=[${keyboard.spaceActivated?.pressedChips ?? ""}] toggleFocusVisible=${keyboard.toggleFocusVisible} themeToggled=${keyboard.themeToggled} toggleAria=[${keyboard.ariaTrail ?? ""}] toggleDark=[${keyboard.darkTrail ?? ""}]`,
	);
}

if (fatal) {
	console.error(`screenshot harness FAIL: ${fatal.message}`);
	process.exit(1);
}

const failures = [...pageErrors];
const noEvidenceMessage = "No compliance evidence yet";

for (const entry of truth) {
	const wantsDark = entry.scheme === "dark";
	if (entry.dark !== wantsDark)
		failures.push(`${entry.view}: expected ${entry.scheme}, got ${entry.dark ? "dark" : "light"}`);
	if (entry.rows === 0 && process.env.ALLOW_EMPTY !== "1")
		failures.push(`${entry.view}: no fleet rows rendered`);
	if (entry.scrollWidth > entry.viewportWidth)
		failures.push(
			`${entry.view}: horizontal overflow (${entry.scrollWidth} > ${entry.viewportWidth})`,
		);
	if (entry.pressedChips.join() !== "All" || !entry.pressedChipHighlighted)
		failures.push(
			`${entry.view}: the All chip must read as selected on first paint (pressed=[${entry.pressedChips}] highlighted=${entry.pressedChipHighlighted})`,
		);
	const stacked = entry.theadDisplay === "none";
	if (stacked !== (entry.layout === "stacked"))
		failures.push(
			`${entry.view}: the fleet table is ${stacked ? "stacked" : "in columns"} at ${entry.viewportWidth}px, expected ${entry.layout === "stacked" ? "stacked rows" : "columns in a scroll box"} (thead display=${entry.theadDisplay})`,
		);
	if (!stacked && !entry.headerSticky)
		failures.push(
			`${entry.view}: the column header does not stick to the top of the table's box (sticky=${entry.headerSticky})`,
		);
	if (!stacked && entry.pageScrolls)
		failures.push(
			`${entry.view}: the page itself scrolls (${entry.pageHeight}px of content in a ${entry.viewportHeight}px viewport); with the table in columns only the fleet table scrolls, inside its box`,
		);
	if (!stacked && entry.tableScrolls !== entry.tableOverflows)
		failures.push(
			`${entry.view}: the fleet table's box ${entry.tableOverflows ? "does not scroll although the table is taller than the box's height limit" : "scrolls although the table fits the box"} (tableScrolls=${entry.tableScrolls})`,
		);
	if (stacked && entry.tableScrolls)
		failures.push(
			`${entry.view}: the fleet table's box scrolls in the stacked layout, where the page is the scroller`,
		);

	// The stream replaces the table body on every publish, so an empty fleet
	// must not rely on markup inside it: the table is hidden and the page
	// says so. Any other fleet shows the table under the All chip, which is
	// selected at first paint.
	const emptyFleet = entry.rows === 0;
	const saysNoEvidence = entry.emptyMessages.some((message) => message.includes(noEvidenceMessage));
	if (emptyFleet && (entry.tableDisplay !== "none" || !saysNoEvidence))
		failures.push(
			`${entry.view}: an empty fleet must hide the table and say that no evidence exists (table display=${entry.tableDisplay}, messages=[${entry.emptyMessages}])`,
		);
	if (!emptyFleet && entry.tableDisplay === "none")
		failures.push(
			`${entry.view}: the fleet table is hidden although the All chip is selected and the fleet has ${entry.rows} repos`,
		);
}

for (const entry of scrolled) {
	if (entry.scrollTop === 0)
		failures.push(
			`scrolled ${entry.view}: the fleet table's box did not scroll although its table overflows`,
		);
	if (entry.headerPinOffset > 1)
		failures.push(
			`scrolled ${entry.view}: the column header moved ${entry.headerPinOffset}px away from the top of the table box`,
		);
	// The scroll shadow says that rows follow below, also when the last
	// visible row is not cut off; at the end of the fleet nothing follows.
	if (entry.scrollShadow !== 1)
		failures.push(
			`scrolled ${entry.view}: the table box shows no scroll shadow at ${entry.scrollTop}px although rows follow (opacity ${entry.scrollShadow})`,
		);
	if (entry.scrollShadowAtEnd !== 0)
		failures.push(
			`scrolled ${entry.view}: the table box still shows its scroll shadow at the end of the fleet (opacity ${entry.scrollShadowAtEnd}, scrollTop ${entry.endScrollTop})`,
		);
}

for (const entry of contrast) {
	for (const [name, m] of Object.entries(entry)) {
		if (name === "view" || name === "scheme" || !m) continue;
		if (m.ratio < m.required)
			failures.push(
				`contrast ${entry.view}: ${name} "${m.text}" is ${m.ratio}:1 (${m.foreground} on ${m.background}) at ${m.size}px, WCAG AA needs ${m.required}:1`,
			);
	}
}

const noRing = (outline) => outline.startsWith("none") || outline.endsWith(" 0px");
const requireRing = (control, visible, outline) => {
	if (!visible || noRing(outline))
		failures.push(
			`keyboard: the focused ${control} shows no focus ring (visible=${visible}, outline="${outline}")`,
		);
};

if (!keyboard || !keyboard.reached) {
	failures.push(
		`keyboard: Tab never reached the chips and the theme toggle (stops: ${(keyboard?.stops ?? []).join(" > ")})`,
	);
} else {
	requireRing("chip", keyboard.chipFocusVisible, keyboard.chipOutline);
	requireRing("theme toggle", keyboard.toggleFocusVisible, keyboard.toggleOutline);
	if (keyboard.chipActivated?.pressedChips?.join() !== "Failing")
		failures.push(
			`keyboard: Enter on the Failing chip did not select it (pressed=[${keyboard.chipActivated?.pressedChips ?? ""}])`,
		);
	if (keyboard.spaceActivated?.pressedChips?.join() !== "Stale")
		failures.push(
			`keyboard: Space on the Stale chip did not select it (pressed=[${keyboard.spaceActivated?.pressedChips ?? ""}])`,
		);
	if (!keyboard.themeToggled)
		failures.push(
			"keyboard: Enter and Space on the theme toggle did not flip and restore the theme",
		);
	if (!keyboard.toggleAriaTracksTheme)
		failures.push(
			`keyboard: the theme toggle's aria-checked does not follow the theme (aria-checked=[${keyboard.ariaTrail ?? ""}], dark=[${keyboard.darkTrail ?? ""}], before, after Enter, after Space)`,
		);
}

if (filterChecks.length === 3) {
	const [stale, failing, all] = filterChecks;
	const light = truth.find((entry) => entry.view === "dashboard-light");
	const fleetStates = light?.visibleStates ?? {};

	// After a state chip is pressed the page shows exactly that state's rows
	// of the unfiltered first paint, or, when the state holds no repo of this
	// fleet, hides the table and names the empty selection. Either outcome is
	// judged against the fleet the page rendered, never against a fleet the
	// harness assumes.
	const stateFilterFailure = (check, emptyMessage) => {
		const state = check.clicked.toLowerCase();
		const wanted = fleetStates[state] ?? 0;
		if (check.pressedChips.join() !== check.clicked || !check.pressedChipHighlighted)
			return `filter: after clicking ${check.clicked}, pressed=[${check.pressedChips}], highlighted=${check.pressedChipHighlighted}`;
		if (wanted === 0) {
			// An empty fleet is explained once, whatever the chip.
			const fleetEmpty = (light?.rows ?? 0) === 0;
			const saysExpected = fleetEmpty
				? check.emptyMessages.length === 1 && check.emptyMessages[0].startsWith(noEvidenceMessage)
				: check.emptyMessages.join() === emptyMessage;
			if (check.visibleRows !== 0 || check.tableDisplay !== "none" || !saysExpected)
				return `filter: after clicking ${check.clicked}, which holds no repo of this fleet: ${check.visibleRows} rows are visible, table display is ${check.tableDisplay}, messages are [${check.emptyMessages}]`;

			return null;
		}
		if (
			check.visibleRows !== wanted ||
			Object.keys(check.visibleStates).join() !== state ||
			check.tableDisplay === "none" ||
			check.emptyMessages.length > 0
		)
			return `filter: after clicking ${check.clicked}, ${check.visibleRows} rows are visible (${JSON.stringify(check.visibleStates)}), expected ${wanted} ${state}; table display is ${check.tableDisplay}, messages are [${check.emptyMessages}]`;

		return null;
	};

	const allFilterFailure = (() => {
		if (all.visibleRows !== all.rows || all.pressedChips.join() !== "All")
			return `filter: after clicking All, ${all.visibleRows} of ${all.rows} rows are visible; pressed=[${all.pressedChips}]`;
		const empty = all.rows === 0;
		const hidden = all.tableDisplay === "none";
		const saysNoEvidence = all.emptyMessages.some((message) => message.includes(noEvidenceMessage));
		if (hidden !== empty || saysNoEvidence !== empty)
			return `filter: after clicking All, table display is ${all.tableDisplay} and messages are [${all.emptyMessages}], but ${empty ? "an empty fleet must hide the table and say that no evidence exists" : "a fleet of " + all.rows + " repos must show its table"}`;

		return null;
	})();

	for (const failure of [
		stateFilterFailure(stale, "No stale repos"),
		stateFilterFailure(failing, "No failing repos"),
		allFilterFailure,
	]) {
		if (failure) failures.push(failure);
	}

	for (const check of filterChecks) {
		console.log(
			`filter ${check.clicked}: visible=${check.visibleRows} table=${check.tableDisplay} messages=[${check.emptyMessages}] states=${JSON.stringify(check.visibleStates)} pressed=[${check.pressedChips}] highlighted=${check.pressedChipHighlighted}`,
		);
	}
}

if (failures.length > 0) {
	console.error(
		`screenshot harness FAIL:\n${failures.map((failure) => `  - ${failure}`).join("\n")}`,
	);
	process.exit(1);
}

console.log(`screenshot harness OK: ${views.length} views in ${outDir}`);
