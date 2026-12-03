#!/usr/bin/env python3
# ============================================================
# REFRESH SCOPE LOOKUP (per-round geographic scope)
#
# Same idea as refresh_preparedness_lookup.py, for a different page:
# automates the manual download the workflow owner used to do by hand
# from the WHO AFRO GPEI "Campaigns" list at
# https://www.poliooutbreaks.com/dashboard/polio/list/accountId/1
# (per-round list of districts/provinces targeted -- vaccine-specific
# "scope").
#
# That old poliooutbreaks.com domain has the same problem as the
# preparedness dashboard did: its login page now redirects to
# poliogo.afro.who.int's WHO SSO ("Se connecter via WHO", no fillable
# username/password fields), which permanently broke any
# browser-automation approach -- confirmed by the workflow owner for
# this specific page too (2026-09-15).
#
# This script therefore uses the exact same fix as
# refresh_preparedness_lookup.py: call poliogo.afro.who.int's own REST
# API directly with the SAME personal API token (GPEI_API_TOKEN --
# nothing new to configure if refresh_preparedness_lookup.py is already
# set up) instead of driving a browser.
#
# Same filtering as the preparedness lookup, for consistency: only
# campaigns whose campaign_types include "polio", and only rounds whose
# computed status is Finished or In Progress (pass --all-statuses to
# turn this off and pull every round regardless of status).
#
# ------------------------------------------------------------
# IMPORTANT -- field names below are a best-effort guess, NOT yet
# confirmed against a live response:
#
# GPEI campaign rounds are known (from the public GPEI/POLIS data model)
# to carry a vaccine-specific "scope" -- a list of {vaccine, list of
# targeted org units (regions/districts)} per round -- but this script
# has not yet been run against the real API with a real token, so the
# exact JSON key names (assumed below: round["scopes"], each entry
# shaped like {"vaccine": ..., "group": {"org_units": [{"name": ...,
# "org_unit_type": ...}, ...]}}) are unconfirmed.
#
# Run this FIRST with --discover before relying on it:
#   python scripts\refresh_scope_lookup.py --discover
# --discover fetches real campaign/round data, does NOT touch
# scope_lookup.xlsx, and instead dumps the raw JSON of the first couple
# of rounds (with whatever scope-shaped keys it can find highlighted)
# to data/lookup/refresh_debug/scope_discovery.json so the field mapping
# in extract_scope_rows() below can be corrected in one pass if the
# guessed key names are wrong. If the normal (non-discover) run can't
# find any scope-shaped data at all, it fails loudly with the same
# instruction rather than silently writing an empty/wrong file.
# ------------------------------------------------------------
#
# SAFETY: same validate-before-install pattern as
# refresh_preparedness_lookup.py --
#   - must have the expected columns
#   - row count must not have collapsed to a small fraction of the
#     previous file's row count (catches a partial/broken fetch)
# If any check fails, the existing scope_lookup.xlsx is left untouched,
# a clear error is printed, and the script exits non-zero. The previous
# file is backed up (data/lookup/backups/) before every successful
# replacement.
#
# Never prints the token itself anywhere.
#
# Setup: none beyond what refresh_preparedness_lookup.py already needs
# -- it reads the same config/secrets.env / GPEI_API_TOKEN.
#
# Usage:
#   python scripts\refresh_scope_lookup.py
#   python scripts\refresh_scope_lookup.py --discover        (inspect real API shape first -- see above)
#   python scripts\refresh_scope_lookup.py --debug            (saves a fetch summary to data/lookup/refresh_debug/)
#   python scripts\refresh_scope_lookup.py --all-statuses      (don't filter to Finished/In Progress)
# ============================================================

import argparse
import json
import os
import shutil
import sys
from datetime import date, datetime
from pathlib import Path

GPEI_API_BASE_URL = "https://poliogo.afro.who.int"

REQUIRED_COLUMNS = ["Country", "OBR Name", "Round Number", "Vaccine", "District"]

MIN_ROW_FRACTION_OF_PREVIOUS = 0.5
MIN_ABSOLUTE_ROWS = 20

# Candidate key names to try, in order, for "the list of scope entries on
# a round" and "the list of org units inside one scope entry" -- kept as
# a list (rather than a single hardcoded key) so a wrong guess is a
# one-line fix here instead of a rewrite, once --discover shows the real
# shape.
ROUND_SCOPE_KEYS = ["scopes", "scope", "vaccine_scopes", "round_scopes"]
ORG_UNIT_LIST_KEYS = ["org_units", "orgunits", "org_units_list", "districts"]
ORG_UNIT_NAME_KEYS = ["name", "org_unit_name", "label"]


def log(msg):
    print(f"[refresh_scope_lookup] {msg}", flush=True)


def fetch_all_campaigns(headers, fieldset, page_limit=100):
    """Paginate GET /api/polio/campaigns/?fieldset=... and return every
    campaign row across all pages, keyed by campaign id. Identical to
    the helper in refresh_preparedness_lookup.py."""
    import requests

    by_id = {}
    page = 1
    while True:
        r = requests.get(
            f"{GPEI_API_BASE_URL}/api/polio/campaigns/",
            headers=headers,
            params={"fieldset": fieldset, "limit": page_limit, "page": page,
                    "campaign_category": "all", "show_test": "true",
                    "is_embedded": "false", "enabled": "true"},
            timeout=60,
        )
        r.raise_for_status()
        data = r.json()
        for c in data.get("campaigns", []):
            by_id[c["id"]] = c
        log(f"  fieldset={fieldset}: page {page}/{data.get('pages')} -- {len(by_id)} campaigns so far")
        if not data.get("has_next"):
            break
        page += 1
    return by_id


def is_polio_campaign(list_entry):
    return any(ct.get("slug") == "polio" for ct in (list_entry.get("campaign_types") or []))


def compute_round_status(round_obj, today):
    """Same Finished / In Progress logic as refresh_preparedness_lookup.py."""
    if round_obj.get("is_planned"):
        return None
    started = round_obj.get("started_at")
    ended = round_obj.get("ended_at")
    if not started:
        return None
    started_d = date.fromisoformat(started)
    if started_d > today:
        return None
    if ended:
        ended_d = date.fromisoformat(ended)
        return "Finished" if ended_d < today else "In Progress"
    return "In Progress"


def find_first_present(d, candidate_keys):
    for k in candidate_keys:
        if k in d and d[k] is not None:
            return k, d[k]
    return None, None


def extract_scope_rows(rnd, obr_name, country, round_label, status):
    """Turn one round's scope data into flat rows: one per
    (vaccine, org unit). Returns [] if no scope-shaped data is found on
    this round (caller decides whether that's fatal)."""
    _, scope_entries = find_first_present(rnd, ROUND_SCOPE_KEYS)
    if not scope_entries:
        return []

    rows = []
    for entry in scope_entries:
        vaccine = entry.get("vaccine") or entry.get("vaccine_name") or ""
        group = entry.get("group") or entry
        _, org_units = find_first_present(group, ORG_UNIT_LIST_KEYS)
        for ou in (org_units or []):
            if isinstance(ou, str):
                district_name = ou
            else:
                _, district_name = find_first_present(ou, ORG_UNIT_NAME_KEYS)
            if not district_name:
                continue
            rows.append({
                "Country": country,
                "OBR Name": obr_name,
                "Round Number": round_label,
                "Round Status": status,
                "Vaccine": vaccine,
                "District": district_name,
            })
    return rows


def fetch_scope_rows(headers, all_statuses):
    today = date.today()
    list_by_id = fetch_all_campaigns(headers, "list")
    calendar_by_id = fetch_all_campaigns(headers, "calendar")
    polio_ids = [cid for cid, c in list_by_id.items() if is_polio_campaign(c)]
    log(f"{len(polio_ids)} of {len(list_by_id)} campaigns are Polio-type.")

    rows = []
    rounds_with_no_scope_data = 0
    rounds_considered = 0
    for cid in polio_ids:
        list_entry = list_by_id[cid]
        cal_entry = calendar_by_id.get(cid)
        if not cal_entry:
            continue
        obr_name = list_entry.get("obr_name")
        country = list_entry.get("top_level_org_unit_name")
        for rnd in cal_entry.get("rounds", []):
            status = compute_round_status(rnd, today)
            if not all_statuses and not status:
                continue
            rounds_considered += 1
            round_label = f"Round {rnd.get('number')}"
            round_rows = extract_scope_rows(rnd, obr_name, country, round_label, status)
            if not round_rows:
                rounds_with_no_scope_data += 1
            rows.extend(round_rows)

    if rounds_considered and rounds_with_no_scope_data == rounds_considered:
        raise RuntimeError(
            f"None of the {rounds_considered} rounds checked had scope data under any of "
            f"{ROUND_SCOPE_KEYS}. The guessed field names in extract_scope_rows() are "
            f"probably wrong for this API. Run with --discover to see the real JSON shape "
            f"and fix ROUND_SCOPE_KEYS / ORG_UNIT_LIST_KEYS / ORG_UNIT_NAME_KEYS above."
        )
    if rounds_with_no_scope_data:
        log(f"WARNING: {rounds_with_no_scope_data} of {rounds_considered} rounds had no "
            f"scope data (no scope defined for that round, or a field-name mismatch -- "
            f"run --discover if this count looks too high).")
    return rows


def run_discover(base_dir: Path, headers) -> bool:
    """Fetch real data and dump the raw shape of a few rounds so the
    field-name guesses above can be confirmed/fixed. Never touches
    scope_lookup.xlsx."""
    list_by_id = fetch_all_campaigns(headers, "list")
    calendar_by_id = fetch_all_campaigns(headers, "calendar")
    polio_ids = [cid for cid, c in list_by_id.items() if is_polio_campaign(c)]

    sample = []
    for cid in polio_ids:
        cal_entry = calendar_by_id.get(cid)
        if not cal_entry or not cal_entry.get("rounds"):
            continue
        sample.append({
            "campaign_id": cid,
            "obr_name": list_by_id[cid].get("obr_name"),
            "rounds": cal_entry["rounds"][:2],
        })
        if len(sample) >= 3:
            break

    debug_dir = base_dir / "data" / "lookup" / "refresh_debug"
    debug_dir.mkdir(parents=True, exist_ok=True)
    out_path = debug_dir / "scope_discovery.json"
    out_path.write_text(json.dumps(sample, indent=2, default=str), encoding="utf-8")
    log(f"Saved raw sample (3 campaigns, up to 2 rounds each) -> {out_path}")
    log("Open that file and check each round object for whatever key holds the "
        "geographic scope (list of districts/regions per vaccine). Then update "
        "ROUND_SCOPE_KEYS / ORG_UNIT_LIST_KEYS / ORG_UNIT_NAME_KEYS at the top of "
        "this script to match.")
    return True


def run(base_dir: Path, debug: bool, discover: bool, all_statuses: bool) -> bool:
    sys.path.insert(0, str(base_dir / "scripts"))
    from _env_loader import load_secrets_env
    load_secrets_env(str(base_dir))

    token = os.environ.get("GPEI_API_TOKEN", "").strip()
    if not token:
        log("FAILED: GPEI_API_TOKEN is not set. Get it from "
            "https://poliogo.afro.who.int/dashboard/api/apitoken and add it to "
            "config\\secrets.env as GPEI_API_TOKEN=... (same token used by "
            "refresh_preparedness_lookup.py -- treat it like a password).")
        return False
    headers = {"Authorization": f"Bearer {token}", "Accept": "application/json"}

    if discover:
        return run_discover(base_dir, headers)

    lookup_dir = base_dir / "data" / "lookup"
    lookup_path = lookup_dir / "scope_lookup.xlsx"
    backup_dir = lookup_dir / "backups"
    debug_dir = (lookup_dir / "refresh_debug") if debug else None
    lookup_dir.mkdir(parents=True, exist_ok=True)

    try:
        rows = fetch_scope_rows(headers, all_statuses)
    except Exception as e:
        log(f"FAILED: could not fetch scope data from the GPEI API ({e}). "
            f"Keeping the existing scope_lookup.xlsx.")
        return False

    if debug_dir is not None:
        try:
            debug_dir.mkdir(parents=True, exist_ok=True)
            summary_path = debug_dir / "gpei_api_scope_fetch_summary.txt"
            summary_path.write_text(
                f"Fetched at: {datetime.now().isoformat()}\n"
                f"Rows fetched: {len(rows)}\n"
                f"Sample row: {rows[0] if rows else '(none)'}\n",
                encoding="utf-8",
            )
            log(f"Saved fetch summary: {summary_path}")
        except Exception as e:
            log(f"Could not save debug summary: {e}")

    import pandas as pd

    tmp_path = lookup_dir / f"_scope_lookup_download_{datetime.now().strftime('%Y%m%d_%H%M%S')}.xlsx"
    try:
        pd.DataFrame(rows).to_excel(tmp_path, index=False)
    except PermissionError as e:
        log(f"FAILED: could not write a temp download file ({e}). Keeping the existing scope_lookup.xlsx.")
        return False

    return validate_and_install(tmp_path, lookup_path, backup_dir)


def validate_and_install(new_path: Path, lookup_path: Path, backup_dir: Path) -> bool:
    import pandas as pd

    if not new_path.exists() or new_path.stat().st_size < 1000:
        log(f"FAILED: downloaded file missing or too small ({new_path}). Keeping the existing scope_lookup.xlsx.")
        return False

    try:
        df = pd.read_excel(new_path)
    except Exception as e:
        log(f"FAILED: downloaded file is not a readable Excel file ({e}). Keeping the existing scope_lookup.xlsx.")
        return False

    missing_cols = [c for c in REQUIRED_COLUMNS if c not in df.columns]
    if missing_cols:
        log(f"FAILED: downloaded file is missing expected columns: {missing_cols}. "
            f"Got columns: {list(df.columns)}. Keeping the existing scope_lookup.xlsx.")
        return False

    new_rows = len(df)
    if new_rows < MIN_ABSOLUTE_ROWS:
        log(f"FAILED: only {new_rows} rows in the download (expected at least {MIN_ABSOLUTE_ROWS}). "
            f"Keeping the existing scope_lookup.xlsx.")
        return False

    if lookup_path.exists():
        try:
            prev_rows = len(pd.read_excel(lookup_path))
            if prev_rows > 0 and new_rows < prev_rows * MIN_ROW_FRACTION_OF_PREVIOUS:
                log(f"FAILED: new file has {new_rows} rows, previous had {prev_rows} "
                    f"(< {int(MIN_ROW_FRACTION_OF_PREVIOUS * 100)}% of previous). "
                    f"Looks like a partial/broken export. Keeping the existing scope_lookup.xlsx.")
                return False
        except Exception as e:
            log(f"Could not read the previous scope_lookup.xlsx to compare row counts ({e}); proceeding anyway.")

    if lookup_path.exists():
        backup_dir.mkdir(parents=True, exist_ok=True)
        backup_path = backup_dir / f"scope_lookup_{datetime.now().strftime('%Y%m%d_%H%M%S')}.xlsx"
        shutil.copy2(lookup_path, backup_path)
        log(f"Backed up previous scope_lookup.xlsx -> {backup_path}")

    shutil.move(str(new_path), str(lookup_path))
    log(f"SUCCESS: scope_lookup.xlsx refreshed ({new_rows} rows).")
    return True


def main():
    parser = argparse.ArgumentParser(description="Refresh data/lookup/scope_lookup.xlsx from the GPEI API (poliogo.afro.who.int), using GPEI_API_TOKEN.")
    parser.add_argument("--base-dir",
                         default=os.environ.get("IM_WORKFLOW_HOME", "C:/Users/TOURE/Documents/im_workflow"),
                         help="im_workflow base directory (default: %(default)s)")
    parser.add_argument("--debug", action="store_true", help="Save a fetch summary to data/lookup/refresh_debug/.")
    parser.add_argument("--discover", action="store_true",
                         help="Dump raw sample JSON to data/lookup/refresh_debug/scope_discovery.json instead of "
                              "writing scope_lookup.xlsx -- run this FIRST to confirm the field-name guesses in "
                              "this script match the real API response.")
    parser.add_argument("--all-statuses", action="store_true",
                         help="Include rounds of every status, not just Finished/In Progress.")
    args = parser.parse_args()

    ok = run(Path(args.base_dir), debug=args.debug, discover=args.discover, all_statuses=args.all_statuses)
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
