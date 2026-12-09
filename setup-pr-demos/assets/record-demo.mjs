// setup-pr-demos helper revision 1
import { mkdir, mkdtemp, rename, rm } from 'node:fs/promises';
import { dirname, join, resolve } from 'node:path';

export async function recordDemo(page, { path, size, actions = false }, run) {
  const output = resolve(path);
  if (!output.endsWith('.webm')) {
    throw new Error('Use a .webm output path for the raw recording.');
  }
  await mkdir(dirname(output), { recursive: true });
  const directory = await mkdtemp(join(dirname(output), '.record-'));
  const draft = join(directory, 'clip.webm');

  try {
    const annotations = actions ? await page.screencast.showActions() : undefined;
    try {
      await page.screencast.start({ path: draft, size });
      try {
        await run();
      } finally {
        await page.screencast.stop();
      }
    } finally {
      await annotations?.dispose();
    }

    await rename(draft, output);
  } finally {
    await rm(directory, { recursive: true, force: true });
  }
}
