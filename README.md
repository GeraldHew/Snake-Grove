# Snake Grove for iPhone

The game is in `www/`. Codemagic turns it into an iPhone app using `codemagic.yaml`. You do not need a Mac.

You need a paid Apple Developer Program membership. A free Apple account cannot use TestFlight or the App Store.

## 1. Put the project on GitHub
1. Unzip this project on your computer.
2. On github.com, make a new **private** repository called `snake-grove`, with nothing in it.
3. Click **uploading an existing file**, open the unzipped folder, select everything inside it and drag it in. Upload the contents, not the folder itself: `codemagic.yaml` must sit at the top level.
4. Click **Commit changes**.

## 2. Register the app with Apple
1. On developer.apple.com, open **Certificates, Identifiers & Profiles > Identifiers** and click **+**.
2. Choose **App IDs**, then **App**. Description: `Snake Grove`. Bundle ID: **Explicit**, `com.snakegrove.app`. Register it.
   If Apple says that ID is taken, choose another, such as `com.yourname.snakegrove`, and put the same one in `codemagic.yaml` after `BUNDLE_ID:` and in `capacitor.config.json` after `"appId":`.
3. On appstoreconnect.apple.com, open **Apps > + > New App**. Platform iOS, name `Snake Grove`, your language, the bundle ID above, SKU `snakegrove1`.
   If the name is taken, Apple tells you here.

## 3. Let Codemagic talk to Apple
1. In App Store Connect, open **Users and Access > Integrations > App Store Connect API**. Click **+**, name it `Snake Grove Key`, access **App Manager**, then **Generate**.
2. Download the `.p8` file. Apple only lets you download it once. Note the **Key ID** and **Issuer ID**.
3. In Codemagic, open your account's **Integrations**, find **Developer Portal**, click **Connect**, and enter the name `Snake Grove Key`, the Issuer ID, the Key ID and the `.p8` file.
   If you already have a key there, keep it and put its name in `codemagic.yaml` after `app_store_connect:`.

## 4. Make a signing key on Windows
1. Open **Command Prompt** (not PowerShell) and run:
   `cd %USERPROFILE%\Documents`
   `ssh-keygen -t rsa -b 2048 -m PEM -f ios_key -q -N ""`
2. Open the new file `ios_key` in Notepad and copy all of it, including the BEGIN and END lines.
3. In Codemagic, add the `snake-grove` repository as an app, open its **Environment variables**, and add:
   name `CERTIFICATE_PRIVATE_KEY`, value: what you copied, group `code-signing`, **Secret** ticked.
4. Keep `ios_key` somewhere safe. Never upload it to GitHub or send it to anyone.

## 5. Build and play
1. In Codemagic, open the app, let it find `codemagic.yaml`, and click **Start new build > Snake Grove to TestFlight**.
2. When it finishes, wait for the build to appear in App Store Connect under **TestFlight**. Apple processes it first.
3. Under **Internal Testing**, make a group and add yourself.
4. Install **TestFlight** from the App Store on your iPhone and accept the invitation.

If a build fails, open the red step in Codemagic and copy its last 30 lines or so. Check that no keys are in the text before sharing it.

## Game Center rankings
The code is in `ios/App/App/CapacitorView.swift`, and the ranking ids are in `www/native.js`. In App Store Connect, under **Game Center**, create seven classic leaderboards with exactly these ids:

| Reference name | Leaderboard ID |
|---|---|
| Endless Easy | `com.snakegrove.endless.easy` |
| Endless Medium | `com.snakegrove.endless.medium` |
| Endless Hard | `com.snakegrove.endless.hard` |
| Total Stars | `com.snakegrove.stars` |
| Arena Easy | `com.snakegrove.arena.easy` |
| Arena Medium | `com.snakegrove.arena.medium` |
| Arena Hard | `com.snakegrove.arena.hard` |

All seven: integer score, best score, high to low. The App ID on developer.apple.com needs **Game Center** ticked.

## Before you submit to the App Store
- The support and privacy pages live in the public `snake-grove-site` repository. The game links to them from Settings, so keep that address working.
- Screenshots are in `store/screenshots`. The icon is already in the app.
- In App Store Connect, fill in the description, age rating, category (Games) and App Privacy (**Data Not Collected**, which is true for this version).

## Changing the version
For an update after launch, change `MARKETING_VERSION` in `ios/App/App.xcodeproj/project.pbxproj` (it appears twice). The build number goes up by itself.
