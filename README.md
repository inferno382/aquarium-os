# Build your own ASCII Aquarium OS image

This project builds a custom Raspberry Pi OS image (a file you flash to an SD card) that starts the ASCII aquarium full screen every time the Pi powers on. GitHub builds it for you for free, so you do not need Linux or any special software.

> Honest note: I could not run this build myself. It uses Raspberry Pi's official image builder (pi-gen) through a well-known GitHub Action, but you may need a tweak or two on the first run. If the build fails, see "If the build fails" at the end.

## What you get

- Raspberry Pi OS (Debian Trixie, 64-bit) with the minimal desktop and Chromium. No office apps or extras, so it is lean enough for a 1 GB Pi 4.
- The aquarium installed at `/opt/aquarium/ascii-aquarium.html`.
- Automatic desktop login, and the aquarium opens full screen at boot.
- Screen blanking turned off.

## Before you start

- A free GitHub account: https://github.com/signup
- Raspberry Pi Imager 2.0 or newer on your computer.
- A microSD card of 16 GB or more.

## Step 1. Make a private repository

1. Sign in to GitHub and click the **+** at the top right, then **New repository**.
2. Name it `aquarium-os`.
3. Choose **Private**.
4. Leave "Add a README file" **unchecked**, then click **Create repository**.

## Step 2. Upload these files

1. Unzip `aquarium-image-builder.zip` on your computer.
2. On the new repository page, click **uploading an existing file**.
3. Open the unzipped folder and drag its **contents** into the browser (the `.github` folder, the `stage-aquarium` folder, and this README), not the outer folder itself.
4. Click **Commit changes**.

If the `.github` folder does not upload (some computers hide folders starting with a dot):
1. In the repository click **Add file**, then **Create new file**.
2. In the name box type `.github/workflows/build-image.yml` (typing the slashes creates the folders).
3. Open `build-image.yml` from the unzipped folder in Notepad, copy everything, paste it into the big box, and click **Commit changes**.

## Step 3. Optional: set a login password

By default the image has no password. The Pi just runs the aquarium, and nobody can log in or connect over SSH. That is the safest choice.

If you want to log in (for example to update things over SSH), add a password:

1. In the repository go to **Settings**, then **Secrets and variables**, then **Actions**.
2. Click **New repository secret**.
3. Name: `PI_PASSWORD`. Value: the password you want. Click **Add secret**.

With that secret set, the username is `pi` and SSH is switched on.

## Step 4. Build the image

1. Click the **Actions** tab. If GitHub asks you to enable workflows, click the green button.
2. Click **Build aquarium image** in the list on the left.
3. Click **Run workflow**, then the green **Run workflow** button.
4. Wait. The first build usually takes 30 to 60 minutes. Reload the page to check progress. A green tick means it worked.

## Step 5. Download the image

1. Click the finished run.
2. Scroll to the **Artifacts** section at the bottom and click **aquarium-os-image**.
3. Unzip what you downloaded. Inside is a file ending in `.img.xz`. Keep it as it is. Raspberry Pi Imager reads `.xz` files directly.

Artifacts are deleted after 14 days. Run the build again if you need a fresh copy.

## Step 6. Flash it

1. Open Raspberry Pi Imager and choose your Raspberry Pi model.
2. For the operating system, scroll down and choose **Use custom**, then pick the `.img.xz` file.
3. Choose your SD card and write.
4. If Imager asks to customise settings (Wi-Fi, user), you can skip it.
5. Put the card in the Pi and power it on.

The first boot takes a few minutes. The Pi sets up the card's storage and may restart once on its own. Then the desktop appears and the aquarium opens full screen.

## Adding Wi-Fi (optional)

The aquarium does not need the internet. To add Wi-Fi anyway, after flashing open the card's `bootfs` drive on your computer, edit the file `network-config` using the example in the SD card kit's `network-config` file, and save it. The Wi-Fi country is set to `US` in the workflow file. Change `wpa-country` in `.github/workflows/build-image.yml` if you are elsewhere.

## Changing the aquarium later

1. In the repository open `stage-aquarium/01-aquarium/files/`.
2. Click **Add file**, then **Upload files**, and upload the new `ascii-aquarium.html` with the same name to replace it.
3. Commit. GitHub starts a new build by itself. Download and flash the new image as above.

## Using the aquarium

- **Add fish / Remove fish** at the top left. The **A** key also adds a fish.
- **Sound: off** turns on quiet water and bubble sounds. Browsers only allow sound after a click.
- **Customize** changes water colour, floor, plants, decoration, bubbles, performance mode, and frame rate.
- **Alt+F4** leaves full screen.

## If the build fails

1. Click the red run in the **Actions** tab, then click the failed step (usually "Build Raspberry Pi OS image").
2. Copy the last 50 lines or so and send them to me.

Likely causes and fixes:

- **"Couldn't find ref" for pi-gen.** Raspberry Pi has reorganised pi-gen over time. In `build-image.yml` add a line `pi-gen-version: master` under `with:` (or try `arm64`), and commit.
- **Package `chromium` not found.** Edit `stage-aquarium/00-install-packages/00-packages` and change `chromium` to `chromium-browser`, then commit.
- **Out of disk space.** Make sure `increase-runner-disk-size: true` is still in the workflow file.

## If the Pi boots but the aquarium does not appear

- **A login screen appears.** Press Ctrl+Alt+F2 for a text console, or connect a keyboard and run `sudo raspi-config`, then System Options, Boot / Auto Login, Desktop Autologin. Without a password set, use the SD card kit method from the earlier guide instead, or build again with a `PI_PASSWORD` secret.
- **Desktop appears but no aquarium.** The launch line should be at the end of `/etc/xdg/labwc/autostart`. Test it by opening a terminal and running `aquarium-launch`.
- **Pi shows a rainbow or blank screen at boot.** The image did not write properly. Reflash with Imager and let it finish verifying.
