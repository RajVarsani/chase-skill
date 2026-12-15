---
name: chase
description: Chase people on blockers until they are done. Use when the user asks to chase, nag, ping or remind reviewers or owners about PR reviews or any blocker, on a schedule. Tags only the still-outstanding people in a Slack thread at a fixed interval inside working hours, then stops by itself.
---

# chase

Tag outstanding people in Slack at an interval until each target is done.

## Inputs (ask only for what is missing)

| Input | Default |
| --- | --- |
| Targets: GitHub PR URL, or a blocker with a check command or condition | none |
| People per target (names, emails or Slack IDs) | none |
| Slack thread or channel link | none |
| Interval | 1h |
| Window | Mon-Fri 09:00-18:00, user's timezone |
| Max pings | none |
| Token env var | `SLACK_USER_TOKEN` |

Never tag the user. Asking for a chase approves the tag posts only, nothing else.

## Done conditions

- PR: `scripts/check_pr.sh <pr-url>` prints `done` (APPROVED, merged or closed), `open`, or `error` (exit 2).
- Other blocker: run the user's check command (exit 0 = done), or the user says it is resolved.

## Setup

1. Resolve Slack IDs: `scripts/resolve_user.sh <email-or-name>` prints a user ID.
2. Confirm back in one short block: targets, target-to-people map, thread, interval, window, cap.
3. Post the first tag now: `scripts/post_tags.sh <thread-link> <ID>...`.
4. Arm the schedule (below). Save the state (map, thread, interval, window, cap, ping count) where each tick can read it.

## Tick

1. Outside the window or weekend: print `skip: outside window`, stop.
2. Check every target. Drop the people of each done target.
3. A target that cannot be read: report once, disable the schedule, stop.
4. Nobody left: disable the schedule, print `all done, chase stopped`.
5. Cap reached: disable the schedule, print `max pings reached, chase stopped`.
6. Otherwise post the tags with `scripts/post_tags.sh`, print `tagged: <names>`.

Message body is pure tags: `<@U1> <@U2>`. No text, no emoji. Never post the nudge as a GitHub PR comment.

The user saying stop, or resolved for a target, ends it immediately.

## Scheduling

| Harness | Use |
| --- | --- |
| T3 Code | scheduled task bound to this thread, run every interval |
| Claude Code | `/loop <interval>` or a CronCreate-style tool if present |
| Other | cron or launchd running the agent CLI headless with the saved state |

Disable means delete the scheduled task, cancel the loop or remove the cron entry.

## Slack

Posting uses `chat.postMessage` with a user token from the token env var, so tags come from the user. Needs scopes `chat:write` and `users:read.email` (or `users:read`). The scripts read the token from the environment and never print it.
