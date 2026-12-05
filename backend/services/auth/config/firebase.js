import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { initializeApp, cert } from "firebase-admin/app";

const __dirname = path.dirname(fileURLToPath(import.meta.url));

function loadServiceAccount() {
  if (process.env.FIREBASE_SERVICE_ACCOUNT_JSON) {
    return JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT_JSON);
  }
  const keyPath = path.join(__dirname, "../serviceAccountkey.json");
  return JSON.parse(fs.readFileSync(keyPath, "utf8"));
}

export const app = initializeApp({
  credential: cert(loadServiceAccount()),
});
