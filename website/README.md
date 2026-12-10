# PoseUp website

Static site for Neuware’s PoseUp iPhone app. The landing page, shooting walkthrough, FAQ, privacy policy, terms, and support are included. The photography comes from the bundled PoseUp reference catalog.

## Preview

From this directory, run `python3 -m http.server 8080 --bind 127.0.0.1 --directory public` and open `http://127.0.0.1:8080/`.

## Vercel

Import the repository into Vercel and set **Root Directory** to `website`. Select **Other** for Framework Preset. The included configuration serves `public` with no install or build command. Alternatively, drop the `public` folder into Vercel Drop. Only the contents of `public` should be deployed.

After deployment, use `/privacy/` for the privacy policy URL and `/support/` for the support URL. The public iPhone listing is unconfirmed. Update the availability section of `public/index.html` when a verified App Store or TestFlight URL is available. Confirm the published privacy disclosures match the signed distribution build and Vercel settings.
