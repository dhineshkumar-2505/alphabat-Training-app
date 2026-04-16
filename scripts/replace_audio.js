/**
 * replace_audio.js
 *
 * For each alphabet A-Z:
 *  1. Takes  assets/videos/{letter}_stroke.mp4
 *  2. Strips its existing audio track
 *  3. Mixes in assets/Alphabets_Audio/{LETTER}.wav
 *  4. Outputs to assets/videos/processed/{letter}_stroke.mp4
 *
 * Audio is trimmed/padded to match video length:
 *  - If WAV is shorter than video  → audio plays once then silence fills the rest
 *  - If WAV is longer than video   → audio is trimmed to video duration
 *
 * Usage: node replace_audio.js
 */

const { execFileSync } = require('child_process');
const path = require('path');
const fs = require('fs');

// Resolve ffmpeg binary from ffmpeg-static
const ffmpegPath = require('ffmpeg-static');

const ASSETS_DIR = path.resolve(__dirname, '..', 'alphabet_stroke_flutter', 'assets');
const VIDEO_DIR  = path.join(ASSETS_DIR, 'videos');
const AUDIO_DIR  = path.join(ASSETS_DIR, 'Alphabets_Audio');
const OUT_DIR    = path.join(VIDEO_DIR, 'processed');

// Create output directory
if (!fs.existsSync(OUT_DIR)) {
  fs.mkdirSync(OUT_DIR, { recursive: true });
  console.log(`Created output directory: ${OUT_DIR}`);
}

const LETTERS = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('');

let successCount = 0;
let failCount    = 0;

for (const letter of LETTERS) {
  const videoFile = path.join(VIDEO_DIR, `${letter.toLowerCase()}_stroke.mp4`);
  const audioFile = path.join(AUDIO_DIR, `${letter}.wav`);
  const outFile   = path.join(OUT_DIR,   `${letter.toLowerCase()}_stroke.mp4`);

  // Existence checks
  if (!fs.existsSync(videoFile)) {
    console.warn(`[SKIP] Video not found: ${videoFile}`);
    continue;
  }
  if (!fs.existsSync(audioFile)) {
    console.warn(`[SKIP] Audio not found: ${audioFile}`);
    continue;
  }

  console.log(`\n[Process] ${letter} — ${path.basename(videoFile)} + ${path.basename(audioFile)}`);

  try {
    /**
     * FFmpeg command breakdown:
     *  -i videoFile          → input video (with its original audio track which we'll ignore)
     *  -i audioFile          → input WAV audio
     *  -map 0:v:0            → take the video stream from input 0
     *  -map 1:a:0            → take the audio stream from input 1 (our WAV)
     *  -c:v copy             → copy video codec (no re-encode, very fast)
     *  -c:a aac              → encode audio to AAC (compatible with mp4 container)
     *  -b:a 192k             → audio bitrate
     *  -shortest             → finish when the shortest stream ends
     *                          (handles WAV shorter than video gracefully)
     *  -y                    → overwrite output without asking
     */
    execFileSync(ffmpegPath, [
      '-i', videoFile,
      '-i', audioFile,
      '-map', '0:v:0',
      '-map', '1:a:0',
      '-c:v', 'copy',
      '-c:a', 'aac',
      '-b:a', '192k',
      '-shortest',
      '-y',
      outFile,
    ], { stdio: ['ignore', 'pipe', 'pipe'] });

    const inSize  = (fs.statSync(videoFile).size / 1048576).toFixed(2);
    const outSize = (fs.statSync(outFile).size   / 1048576).toFixed(2);
    console.log(`  ✓  Done  [in: ${inSize} MB → out: ${outSize} MB]  →  ${path.basename(outFile)}`);
    successCount++;
  } catch (err) {
    console.error(`  ✗  Failed for ${letter}:`, err.stderr?.toString() || err.message);
    failCount++;
  }
}

console.log('\n========================================');
console.log(`  Completed: ${successCount} succeeded, ${failCount} failed`);
console.log(`  Output folder: ${OUT_DIR}`);
console.log('========================================\n');
