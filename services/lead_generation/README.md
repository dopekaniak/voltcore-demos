# Lead generation

Finds local businesses on Google Maps and ranks those without a website first.

Run from the workspace root:

```bash
python3 -m venv .venv && source .venv/bin/activate   # Windows: .venv\Scripts\activate
pip install -r services/lead_generation/requirements.txt
python -m camoufox fetch
python services/lead_generation/camoufox_lead_scraper.py -q "HVAC contractors in Mooresville NC" -m 25 --only-websiteless
```

- Settings come from `.env` in the workspace root (`N8N_LEAD_WEBHOOK_URL`, `CAMOUFOX_PROXY`).
- Results go to `projects/leads/`, which git ignores. In a cloud session, download them before the session ends.
- Not production-ready: it has not been through the 20-point checklist in `CLAUDE.md`.
