const crypto = require("node:crypto");
const fs = require("node:fs");
const path = require("node:path");
const { execFileSync, spawnSync } = require("node:child_process");
const { createWriteStream } = require("node:fs");
const { Transform } = require("node:stream");
const { pipeline } = require("node:stream/promises");
const { Readable } = require("node:stream");

const flutterVersion = "3.47.4";
const projectDirectory = path.join(__dirname, "..", "mobile", "collegio_mobile");

async function downloadFlutterSdk() {
  const cacheDirectory = path.join(
    process.cwd(),
    ".vercel",
    "cache",
    `flutter-${flutterVersion}`,
  );
  const flutterDirectory = path.join(cacheDirectory, "flutter");
  const flutterExecutable = path.join(flutterDirectory, "bin", "flutter");

  if (fs.existsSync(flutterExecutable)) return flutterExecutable;

  fs.mkdirSync(cacheDirectory, { recursive: true });

  const manifestResponse = await fetch(
    "https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json",
  );
  if (!manifestResponse.ok) {
    throw new Error(`Could not fetch Flutter releases: ${manifestResponse.status}`);
  }

  const manifest = await manifestResponse.json();
  const release = manifest.releases.find(
    (item) => item.channel === "stable" && item.version === flutterVersion,
  );
  if (!release || !release.sha256) {
    throw new Error(`Flutter ${flutterVersion} stable release was not found`);
  }

  const archivePath = path.join(cacheDirectory, "flutter-sdk.tar.xz");
  const archiveResponse = await fetch(`${manifest.base_url}/${release.archive}`);
  if (!archiveResponse.ok || !archiveResponse.body) {
    throw new Error(`Could not download Flutter SDK: ${archiveResponse.status}`);
  }

  const digest = crypto.createHash("sha256");
  const hashStream = new Transform({
    transform(chunk, encoding, callback) {
      digest.update(chunk);
      callback(null, chunk);
    },
  });

  await pipeline(
    Readable.fromWeb(archiveResponse.body),
    hashStream,
    createWriteStream(archivePath),
  );

  if (digest.digest("hex") !== release.sha256) {
    fs.rmSync(archivePath, { force: true });
    throw new Error("Flutter SDK archive checksum did not match");
  }

  try {
    execFileSync("tar", ["-xf", archivePath, "-C", cacheDirectory], {
      stdio: "inherit",
    });
  } finally {
    fs.rmSync(archivePath, { force: true });
  }

  if (!fs.existsSync(flutterExecutable)) {
    throw new Error("Flutter SDK extraction did not produce the Flutter executable");
  }

  return flutterExecutable;
}

function runFlutter(executable, args) {
  const result = spawnSync(executable, args, {
    cwd: projectDirectory,
    env: {
      ...process.env,
      CI: "true",
      FLUTTER_SUPPRESS_ANALYTICS: "true",
    },
    shell: process.platform === "win32",
    stdio: "inherit",
  });

  if (result.error) throw result.error;
  if (result.status !== 0) {
    throw new Error(`Flutter command failed with exit code ${result.status}`);
  }
}

async function main() {
  let flutterExecutable;

  if (process.platform === "linux") {
    flutterExecutable = await downloadFlutterSdk();
  } else {
    flutterExecutable =
      process.env.FLUTTER_BIN ||
      (process.platform === "win32" ? "flutter.bat" : "flutter");
  }

  runFlutter(flutterExecutable, ["pub", "get"]);
  runFlutter(flutterExecutable, [
    "build",
    "web",
    "--release",
    `--dart-define=API_BASE_URL=${process.env.API_BASE_URL || ""}`,
  ]);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
