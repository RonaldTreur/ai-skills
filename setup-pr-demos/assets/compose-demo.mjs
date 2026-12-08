// setup-pr-demos helper revision 1
import { spawnSync } from 'node:child_process';
import { mkdir, mkdtemp, readFile, rename, rm, stat } from 'node:fs/promises';
import { dirname, join, resolve } from 'node:path';

function isEvenDimension(value) {
  return Number.isInteger(value) && value > 0 && value % 2 === 0;
}

function clipArguments(clip, index, inputDirectory, output) {
  const { still, video, start, duration } = clip ?? {};
  const source = still ?? video;
  if (typeof source !== 'string' || source.trim() === '' || (still != null && video != null)) {
    throw new Error(`Clip ${index + 1} needs exactly one still or video path.`);
  }
  if (start !== undefined && (still != null || !Number.isFinite(start) || start < 0)) {
    throw new Error(`Clip ${index + 1} has an invalid video start time.`);
  }
  if ((still != null || duration !== undefined) && (!Number.isFinite(duration) || duration <= 0)) {
    throw new Error(`Clip ${index + 1} needs a positive duration.`);
  }

  const path = resolve(inputDirectory, source);
  if (path === output) {
    throw new Error(`Clip ${index + 1} is also the output file.`);
  }

  const args = [];
  if (still != null) args.push('-loop', '1', '-framerate', '30');
  if (start !== undefined) args.push('-ss', String(start));
  if (duration !== undefined) args.push('-t', String(duration));
  return [...args, '-i', path];
}

async function compose(manifestPath, outputPath) {
  if (!manifestPath || !outputPath || !outputPath.endsWith('.mp4') || process.argv.length !== 4) {
    throw new Error('Usage: node compose-demo.mjs manifest.json output.mp4');
  }

  const manifest = resolve(manifestPath);
  const output = resolve(outputPath);
  const { width = 1280, height = 720, clips } = JSON.parse(await readFile(manifest, 'utf8'));
  if (!isEvenDimension(width) || !isEvenDimension(height) || !Array.isArray(clips) || clips.length === 0) {
    throw new Error('Use positive even dimensions and provide at least one clip.');
  }

  const inputs = clips.flatMap((clip, index) => clipArguments(clip, index, dirname(manifest), output));
  const normalize = clips.map((_, index) =>
    `[${index}:v]scale=${width}:${height}:force_original_aspect_ratio=decrease:force_divisible_by=2,` +
    `pad=${width}:${height}:(ow-iw)/2:(oh-ih)/2,setsar=1,fps=30,format=yuv420p,setpts=PTS-STARTPTS[v${index}]`
  );
  const joinClips = clips.map((_, index) => `[v${index}]`).join('') +
    `concat=n=${clips.length}:v=1:a=0[out]`;
  const filter = [...normalize, joinClips].join(';');

  await mkdir(dirname(output), { recursive: true });
  const directory = await mkdtemp(join(dirname(output), '.compose-'));
  const draft = join(directory, 'demo.mp4');
  try {
    const ffmpeg = process.env.FFMPEG_PATH || 'ffmpeg';
    const result = spawnSync(ffmpeg, [
      '-hide_banner', '-loglevel', 'error', '-nostdin', '-abort_on', 'empty_output', ...inputs,
      '-filter_complex', filter, '-map', '[out]', '-an',
      '-c:v', 'libx264', '-crf', '22', '-movflags', '+faststart', draft,
    ], { stdio: 'inherit' });
    if (result.error) throw result.error;
    if (result.status !== 0) throw new Error(`FFmpeg failed (${result.signal ?? result.status}).`);

    const { size } = await stat(draft);
    await rename(draft, output);
    process.stdout.write(`${output} (${size} bytes)\n`);
  } finally {
    await rm(directory, { recursive: true, force: true });
  }
}

compose(process.argv[2], process.argv[3]).catch((error) => {
  process.stderr.write(`${error.message}\n`);
  process.exitCode = 1;
});
