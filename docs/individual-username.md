# Username Recon (`individual/username`)

Searches for a username across 74 social networks and online platforms,
and lists the profile URLs where it appears.

- **Source:** `lib/based_recon/modules/individual/username_finder.rb`
  (`UsernameFinder`)

## Purpose

Find out where a username is registered. The module requests the profile
page for the username on each site and reports the sites that answer with
a profile page instead of a "not found" page.

## Inputs

| Input | Format |
| --- | --- |
| `TARGET` | A username, for example `exampleuser` |

In the console the expected input is shown as `target username`. No other
input is needed.

## How to run

- **Visual HUD menu:** launch `ruby bin/basedrecon` and pick
  **Username Recon**.
- **Console:** launch `ruby bin/basedrecon --console`, then:

```text
basedrecon > use individual/username
basedrecon (individual/username) > set target exampleuser
basedrecon (individual/username) > run
```

## Example output

The output format is fixed by the module; the values below are
illustrative.

```text
[*] Searching for 'exampleuser' in 74 sites...

[+] GitHub         : https://www.github.com/exampleuser
[+] Reddit         : https://www.reddit.com/user/exampleuser

[*] Search completed! Found 2 profiles.
```

Each found profile is printed as `[+] <site> : <profile URL>`, and the
run ends with the total number of profiles found. `run` also returns the
list of found profile URLs.

## API keys

None. The module only makes plain HTTP requests to the public profile
pages.

## Notes

- Detection is heuristic: a site counts as found when its profile page
  does not contain the site's "not found" marker and the request does not
  fail, so results can include false positives.
- Requests use a random browser User-Agent and a 5 second timeout, and
  run in parallel (one thread per site).
- Sites that fail to answer (HTTP error, timeout, login wall) are
  silently skipped.
