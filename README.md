# chase

Agent skill that tags only the still-outstanding people in a Slack thread at a fixed interval until their PRs or blockers are done, then stops.

## Install

```
npx skills add RajVarsani/chase-skill
```

## Example

> Chase @alice and @bob on https://github.com/acme/app/pull/12 in <slack thread link>, every 1h.

Set `SLACK_USER_TOKEN` (user token with `chat:write`, `users:read.email`) first. Tags are posted as you, as bare mentions, only on weekdays 09:00-18:00 by default.

## License

MIT
