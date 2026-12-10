# PoseUp website

Static site for Neuware’s PoseUp iPhone app. The landing page, shooting walkthrough, FAQ, privacy policy, terms, and support are included. The photography comes from the bundled PoseUp reference catalog.

## Preview

From this directory, run `python3 -m http.server 8080 --bind 127.0.0.1 --directory public` and open `http://127.0.0.1:8080/`.

## Vercel

Connect the repository to Vercel and select `website` as the **Production Branch** if the project’s main URL should serve this site. The **Root Directory** can be left at the repository root or set to `website`. The matching `vercel.json` in either directory selects the static site and disables install and build commands. Alternatively, drop the `public` folder into Vercel Drop.

If an existing URL returns a 404, check that the latest commit from `website` reached **Ready** in Vercel. A deployment created before the branch or root setting changed needs a new deployment. Use the current deployment URL or its assigned domain.

After deployment, use `/privacy/` for the privacy policy URL and `/support/` for the support URL. The public iPhone listing is unconfirmed. Update the availability section of `public/index.html` when a verified App Store or TestFlight URL is available. Confirm the published privacy disclosures match the signed distribution build and Vercel settings.
