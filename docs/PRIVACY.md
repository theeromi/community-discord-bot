# Privacy Policy

_Last updated: 2026-07-28_

> **Operators:** replace `[BOT OPERATOR]` and `[CONTACT]` below with your name/community
> and a contact (an email, or a Discord handle). If you host this bot, you are the
> "operator" and this policy describes how **your** instance handles data. Link to this
> page from the Discord Developer Portal → your app → Privacy Policy URL.

This Privacy Policy explains what data the Discord bot operated by **[BOT OPERATOR]** (the "Bot") collects, why, and how it is handled.

## Who this applies to

Anyone who interacts with the Bot in a Discord server where it is present. By using the Bot's commands or features, you acknowledge this policy.

## What the Bot stores

The Bot stores the minimum data needed to provide its features, in a local database controlled by the operator:

| Category | Data | Purpose |
|---|---|---|
| **Identity** | Discord user ID, username | Attribute XP, economy, and settings to you |
| **Activity** | Message count, voice-channel minutes, XP, level | Leveling and role rewards |
| **Profile** | Birthday (only if you set it with `!setbirthday`), join date | Birthday announcements, profile card |
| **Economy** | Virtual currency balance, bank balance, transaction log | The in-server economy game |
| **Social** | Reputation points, achievements/badges, AFK status message | Community features you opt into |
| **Reminders** | Reminder text, target time, channel | Deliver reminders you create with `!remindme` |
| **Moderation** | Audit log of moderation actions (bans, kicks, mutes) taken **by moderators** | Server moderation records |
| **Analytics** | Which commands were used, timestamps (not message contents) | Operational metrics for the operator |

The Bot does **not** store the content of your regular messages. It counts messages for XP but does not log what you say.

## Third-party processing

- **OpenAI** — if the operator has enabled the `!ask` command and configured an OpenAI key, the text you submit **with `!ask`** is sent to OpenAI to generate a response, subject to [OpenAI's privacy policy](https://openai.com/policies/privacy-policy). Do not put sensitive information in `!ask`. If the operator has not enabled it, no data is sent to OpenAI.
- **RSS / news sources** — the Bot fetches public news feeds; this involves no personal data.

The Bot does not sell data, does not serve ads, and does not share your data with anyone except the third-party processors above, as needed to provide a feature you use.

## Data retention

- Profile, economy, and activity data persist while you are a member and the operator runs the Bot.
- Reminders are deleted after they fire (and stale ones are cleaned up automatically).
- The operator keeps periodic database backups for recovery.

## Your choices and rights

- **Don't want a birthday stored?** Simply don't use `!setbirthday`.
- **Don't want to use `!ask`?** Don't run the command — nothing is sent to OpenAI.
- **Deletion / access requests:** contact the operator at **[CONTACT]**. The operator can remove your stored records on request. Note the operator is an individual/community, not a company, and will make reasonable efforts.

## Children

The Bot follows Discord's Terms of Service, which require users to meet Discord's minimum age. The Bot is not directed at children under that age.

## Changes

This policy may be updated. Material changes will be noted by the "Last updated" date above.

## Contact

Questions about this policy or your data: **[CONTACT]**.
