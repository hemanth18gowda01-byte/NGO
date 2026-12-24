# TerraFund

A responsive NGO workspace for the Sepolia deployment listed in the supplied project README. Built with HTML, Tailwind CSS, custom CSS and JavaScript using ethers.js v6.

## Run locally

From this directory:

```sh
python3 -m http.server 8080
```

Open http://localhost:8080. The page loads Tailwind, ethers.js and fonts from CDNs, so it needs internet access. Connect an Ethereum browser wallet and select Sepolia. Transactions require Sepolia ETH for gas; donations also require the amount being donated.

## Workspace

- **Overview:** counts records saved in this browser.
- **Campaigns:** load a campaign by its 32 byte ID, create and activate campaigns with a verified NGO wallet, and donate to active campaigns.
- **Organizations:** register an NGO, request verification, and use the government wallet to review and activate it.
- **Volunteering:** register a volunteer, create or join opportunities, and load available opportunities.
- **Resources and allocations:** register resources, propose allocations and look up records by ID.

The contracts do not expose a campaign, resource or allocation list. Created records are saved locally when their IDs can be derived from the confirmed transaction; other records can be loaded by ID. Browser storage is local to the current browser and origin. Opportunity discovery reads up to 200 indexed entries.

Document references accept a 32 byte hex value or text hashed in the browser. A text hash is a reference, not a stored document.

## Deployment

Contract addresses and minimal ABIs are in `app.js`. The configured chain ID is 11155111 (Sepolia). If the contracts are redeployed, update the addresses and ABIs to match.
