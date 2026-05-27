// =============================================================================
// FIRESTORE UPLOAD SCRIPT — tags + ingredient_types
// =============================================================================
//
// PRE-REQUISITES: Node.js installed (https://nodejs.org)
//
// STEP 1 — Install dependencies
//   Open a terminal in this folder (lib/db_ingredient/) and run:
//
//     npm init -y
//     npm install firebase-admin csv-parse
//
// STEP 2 — Get the Firebase service account key
//   1. Go to https://console.firebase.google.com
//   2. Select your project
//   3. Click the gear icon → "Project Settings"
//   4. Go to the "Service accounts" tab
//   5. Click "Generate new private key" → confirm → a JSON file will download
//   6. Rename it to "serviceAccountKey.json" and place it in this folder
//
//   ⚠️  IMPORTANT: Never commit serviceAccountKey.json to git.
//       Add it to .gitignore if not already there.
//
// STEP 3 — Run the script
//   In this folder, after `npm install`:
//
//     npm run upload
//     npm run upload:ingredients   # só ingredient_types.csv (ignora tags.csv)
//
//   Ou diretamente:
//
//     node upload.js
//     node upload.js --ingredients-only
//
//   The script will upload:
//     • tags.csv             → Firestore collection "tags"
//     • ingredient_types.csv → Firestore collection "ingredient_types"
//       (columns: name_pt, name_en, tag_id, units, image, suggestedShelfLifeDays)
//
//   Each document ID matches the numeric "id" column in the CSV.
//   Re-running is safe — it uses set() which overwrites existing documents.
//
// =============================================================================

const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');
const { parse } = require('csv-parse/sync');

const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });
const db = admin.firestore();

async function uploadTags() {
  const csv = fs.readFileSync(path.join(__dirname, 'tags.csv'), 'utf8');
  const rows = parse(csv, { columns: true, skip_empty_lines: true });

  console.log(`Uploading ${rows.length} tags...`);
  for (const row of rows) {
    await db.collection('tags').doc(row.id).set({
      name: row.name,
    });
    console.log(`  [tag] ${row.id} - ${row.name}`);
  }
  console.log('Tags done.\n');
}

async function uploadIngredientTypes() {
  const csv = fs.readFileSync(path.join(__dirname, 'ingredient_types.csv'), 'utf8');
  const rows = parse(csv, { columns: true, skip_empty_lines: true });

  console.log(`Uploading ${rows.length} ingredient types...`);
  for (const row of rows) {
    const shelf =
      row.suggested_shelf_life_days != null && String(row.suggested_shelf_life_days).trim() !== ''
        ? parseInt(row.suggested_shelf_life_days, 10)
        : NaN;
    await db.collection('ingredient_types').doc(row.id).set({
      name_pt: row.name_pt,
      name_en: row.name_en,
      tag_id: parseInt(row.tag_id),
      units: row.units,
      image: row.image || null,
      suggestedShelfLifeDays: Number.isFinite(shelf) ? shelf : null,
    });
    console.log(`  [ingredient] ${row.id} - ${row.name_en}`);
  }
  console.log('Ingredient types done.\n');
}

async function main() {
  const ingredientsOnly =
    process.argv.includes('--ingredients-only') ||
    process.argv.includes('--ingredientsOnly');

  if (!ingredientsOnly) {
    await uploadTags();
  } else {
    console.log('Skipping tags (--ingredients-only).\n');
  }
  await uploadIngredientTypes();
  console.log('All uploads complete!');
  process.exit(0);
}

main().catch(err => {
  console.error('Upload failed:', err);
  process.exit(1);
});
