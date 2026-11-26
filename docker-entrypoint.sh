#!/bin/sh
set -eu

APP_DIR="/usr/src/microsoftrewardspilot"
CONFIG_DIR="$APP_DIR/config"

mkdir -p "$CONFIG_DIR"
mkdir -p "$APP_DIR/sessions"

node <<'NODE'
const fs = require("fs");

const accountNumbers = [1, 2, 3, 4];

const accounts = accountNumbers
  .map(number => {
    const email = process.env[`ACCT${number}_EMAIL`];
    const password = process.env[`ACCT${number}_PASSWORD`];

    if (!email && !password) {
      return null;
    }

    if (!email || !password) {
      throw new Error(
        `Account ${number} is incomplete. Both ACCT${number}_EMAIL and ACCT${number}_PASSWORD are required.`
      );
    }

    return {
      email,
      password,
      proxy: {
        proxyAxios: false,
        url: "",
        port: 0,
        username: "",
        password: ""
      }
    };
  })
  .filter(Boolean);

if (accounts.length === 0) {
  throw new Error("No accounts were configured through ACCT*_EMAIL and ACCT*_PASSWORD.");
}

fs.writeFileSync(
  "/usr/src/microsoftrewardspilot/config/accounts.json",
  JSON.stringify(accounts, null, 2),
  { mode: 0o600 }
);

console.log(`Generated accounts.json for ${accounts.length} account(s).`);
NODE

if [ ! -f "$CONFIG_DIR/config.json" ]; then
  echo "ERROR: $CONFIG_DIR/config.json is missing." >&2
  exit 1
fi

exec "$@"