// =============================================================================
// FIRESTORE UPLOAD SCRIPT — recipes
// =============================================================================
//
// PRE-REQUISITES: Node.js installed (https://nodejs.org)
//
// STEP 1 — Install dependencies (in this folder: lib/db_recipes/)
//   npm init -y
//   npm install firebase-admin
//
// STEP 2 — Get the Firebase service account key
//   Download from Firebase console → Project Settings → Service accounts
//   Save as "serviceAccountKey.json" in this folder.
//
//   ⚠️ IMPORTANT: Never commit serviceAccountKey.json to git.
//
// STEP 3 — Run
//   node upload_recipes.js
//
// This uploads lib/db_recipes/recipes.json → Firestore collection "recipes".
// Document IDs are the `id` field in the JSON.
//
// =============================================================================

const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');

const serviceAccount = require('./serviceAccountKey');

admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });
const db = admin.firestore();

function nowTimestamp() {
  return admin.firestore.FieldValue.serverTimestamp();
}

async function uploadRecipes() {
  const raw = fs.readFileSync(path.join(__dirname, 'recipes.json'), 'utf8');
  const recipes = JSON.parse(raw);
  if (!Array.isArray(recipes)) {
    throw new Error('recipes.json must be an array');
  }

  console.log(`Uploading ${recipes.length} recipes...`);
  for (const r of recipes) {
    if (!r || typeof r !== 'object') continue;
    if (!r.id || String(r.id).trim() === '') {
      throw new Error('Recipe missing id');
    }
    const id = String(r.id).trim();

    const ingredients = Array.isArray(r.ingredients) ? r.ingredients : [];
    const ingredientTypeIds = ingredients.length
      ? ingredients
          .map(x => (x && x.ingredientTypeId != null ? String(x.ingredientTypeId).trim() : ''))
          .filter(Boolean)
      : (Array.isArray(r.ingredientTypeIds) ? r.ingredientTypeIds.map(x => String(x)).filter(Boolean) : []);

    const steps = Array.isArray(r.steps)
      ? r.steps.map(x => String(x).trim()).filter(Boolean)
      : [];

    await db.collection('recipes').doc(id).set(
      {
        title: (r.title || '').trim(),
        description: (r.description || '').trim(),
        difficulty: (r.difficulty || 'medio').trim(),
        estimatedTime: (r.estimatedTime || '').trim(),
        portions: Number.isFinite(Number(r.portions)) ? Number(r.portions) : 0,
        ingredients,
        ingredientTypeIds, // backward-compat / easier queries
        steps,
        macros: r.macros || null,
        image: r.image ? String(r.image).trim() : null,
        createdAt: nowTimestamp(),
        updatedAt: nowTimestamp(),
      },
      { merge: true },
    );

    console.log(`  [recipe] ${id} - ${r.title}`);
  }
  console.log('Recipes done.\n');
}

async function main() {
  await uploadRecipes();
  console.log('All uploads complete!');
  process.exit(0);
}

main().catch(err => {
  console.error('Upload failed:', err);
  process.exit(1);
});

