# Dubai move: money plan

A one-page planner for moving costs in AED and INR. Entries stay in the visitor's browser.

## Set up

1. **Turn on the site.** Settings, Pages, Source: choose **GitHub Actions**.
2. **Add the API key.** Settings, Secrets and variables, Actions, **New repository secret**.
   Name: `EXCHANGE_RATE_API_KEY`. Secret: the key from exchangerate-api.com.
3. **Publish.** Actions, "Publish planner with today's rate", **Run workflow**.

Never put the key in `index.html` or any other file here. Everything in this repository is public.

## How the rate works

Every day at 6:07 am Dubai time a job reads the key from the secret, asks ExchangeRate-API for the AED to INR rate and publishes
only the rate as `rate.json`. If the file is missing or more than 3 days old, the page uses the open,
keyless link instead.

GitHub pauses daily jobs in public repositories after 60 days without activity. If that happens, press
**Enable workflow** in the Actions tab. The page keeps working in the meantime.
