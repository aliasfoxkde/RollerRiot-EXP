# P7-06: Browser check of the live build

**Create or edit only:** nothing. This task changes no files.

## Steps
1. Push this phase's commits to `main`.
2. Wait for the Pages workflow (`.github/workflows/pages.yml`, set up in P4-09) to pass.
3. STOP and hand over to the human:
   - Open the live GitHub Pages URL.
   - Play a full match.
   - Check the browser console for errors.
   - Check that this phase's changes look and sound right.

## Done when

1. `python tools/rr.py check P7-06` prints `PASS P7-06`.
2. STOP. Tell the human what to look at. Only the human runs `python tools/rr.py approve P7-06`.