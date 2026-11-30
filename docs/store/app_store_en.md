# App Store page — English (en-US)

> Agent 6, Stage 4. Limits are App Store Connect's; the number in brackets is the current
> length. No prices, real company names, ranking/award claims or review quotes. Rival firm
> names in the game are fictional.

## App name (max 30)

```
Hafriyat Patronu: Dig Tycoon
```
(28) — "Hafriyat Patronu" is the brand (Turkish for "Excavation Boss") and stays the same in
every locale; the suffix tells English speakers what the game is.

## Subtitle (max 30)

```
Win bids, dig, grow your fleet
```
(30)

## Promotional text (max 170)

Can be changed without a new build.

```
Undercut rivals in live bidding, win the contract, tap to dig and collect your payment. Grow your trucks, excavators and crew into Istanbul's top excavation firm.
```
(162)

## Description (max 4000)

```
Bid on the tender, win the job, dig, get paid, grow your fleet. Hafriyat Patronu is a fast-paced excavation company tycoon game, played in landscape.

You start with one dump truck and a rented excavator. From villa foundations to metro stations and beyond, you compete with rival firms and grow district by district across Istanbul.

LIVE BIDDING
• A 20-second countdown and one button: "CUT 2%".
• The profit meter tells you by color: green is profit, yellow is break-even, red is a loss. No math needed.
• Cautious, stubborn and bluffing bot rivals; late bids extend the clock.
• Lost a tender? Invited jobs keep the work flowing.

THE SITE
• A side-view dig site: the pit gets deeper as you dig, full trucks drive off.
• Tap to dig a bucket; keep the rhythm to build up to a x5 combo.
• Catch the golden bucket for a small cash bonus.
• Tapping is optional: your machines finish the job at their own pace.
• Chance cards are always opportunities: extra work, rush bonus, fill buyer, rock vein.

FLEET AND CREW
• Dump trucks, semi dump trailers, 20t / 30t / 50t excavators, loaders and dozers.
• Upgrade every machine up to level 5, or lease it with a down payment and no interest.
• Hire drivers and operators from daily candidates.
• Automate your business with Site Chief, Accountant, Tender Expert and Logistics Chief cards.
• Earn passive income from a dump site and a quarry.

EVERY DAY
• Daily wheel: 1 free spin a day, plus 2 optional spins by watching an ad. The wheel only adds bonus in-game cash to your company.
• 3 new missions every day.
• With a Site Chief, work goes on while you're away; a "While you were away" summary waits for you.

FAIR PLAY
• No debt, no fines, no breakdowns. A late job just gets a small deduction and is never cancelled.
• No account, sign-in or internet connection needed; your progress is saved on your device.
• Rewarded ads are always optional.
• The game is free and contains ads. The only in-app purchase is "Remove Ads": it permanently removes interstitial ads, and rewarded ads stay optional.

Play in English or Turkish.
```

## Keywords (max 100, comma-separated, no spaces)

Words already in the name and subtitle (dig, tycoon, bids, fleet) are not repeated.

```
excavator,truck,construction,digger,builder,simulator,idle,tender,dozer,loader,business,manager
```
(95)

## What's New (v1.0)

```
The first release of Hafriyat Patronu! Live bidding, tap-to-dig sites, fleet and crew management, a daily wheel and daily missions.
```

## Category

- Primary: **Games → Simulation**
- Secondary: **Games → Strategy**

## Age rating notes

App Store Connect → App Information → Age Rating questionnaire:

| Question | Answer | Reason |
|---|---|---|
| Violence, horror, sexual content, profanity, alcohol/drugs | None | |
| Simulated Gambling | None | The daily wheel is not played with real money, cannot be bought, and spins are not sold. It only adds in-game cash that cannot be cashed out. No betting, card or casino games. |
| Loot boxes / paid random rewards | No | Random rewards (wheel, golden bucket) are never sold. |
| Contests | None | |
| Unrestricted Web Access | No | No in-app browser. (An ad may open Safari or the App Store when tapped; that is not unrestricted web access.) |
| User-generated content / chat | No | No real players, chat or sharing. |
| Advertising | Yes | AdMob rewarded + interstitial. In AdMob, block sensitive categories (gambling, alcohol, dating, etc.) and set "Maximum ad content rating" to match the app's age rating (e.g. G / PG). |
| In-app purchases | Yes | One non-consumable: "Remove Ads". No currency packs, no subscriptions. |

Expected result: the lowest age rating (4+). If Apple's questionnaire gives a different
rating, the questionnaire wins; this table only explains the answers.

## App Privacy (privacy nutrition labels)

The app has no server, no account and no analytics of its own; the game save stays on the
device (Hive). Nothing is sent to the developer. The only data collected is collected by the
**Google Mobile Ads SDK (AdMob, including UMP)**. Before submitting, compare with Google's
current "Apple App Store data disclosure" page for AdMob; if Google's list differs, Google's
list wins.

**"Do you or your third-party partners collect data from this app?" → Yes.**

| Data type (App Store Connect name) | Collected | Purposes | Linked to user | Used for tracking |
|---|---|---|---|---|
| Identifiers → Device ID (IDFA only with ATT permission; IDFV) | Yes | Third-Party Advertising, Analytics | No | Yes (IDFA, when ATT is allowed) |
| Usage Data → Advertising Data (ad impressions/clicks) | Yes | Third-Party Advertising, Analytics | No | Yes |
| Usage Data → Product Interaction (app launches, ad interaction) | Yes | Third-Party Advertising, Analytics | No | Yes |
| Location → Coarse Location (approximate, from IP address) | Yes | Third-Party Advertising, Analytics | No | Yes |
| Diagnostics → Crash Data, Performance Data, Other Diagnostic Data | Yes | Analytics | No | No |
| Contact info, health, financial info, contacts, user content, search history, sensitive info | No | | | |
| Purchases → Purchase History | No | | | Purchases go through Apple; the developer never sees payment details and stores nothing on a server. |

Notes:
- "Linked to user" = No because the app has no account or identity; if Google's own
  disclosure marks a type as linked, use Google's answer.
- ATT: `NSUserTrackingUsageDescription` is in Info.plist; order is UMP consent → ATT →
  ads start. If the player declines, no IDFA is collected and non-personalized ads are shown.
- Local notifications are scheduled on the device and collect no data.
- A privacy policy URL is required: host `privacy_policy_en.md` / `privacy_policy_tr.md`
  and enter the link in App Store Connect.

## Still needed from the owner before release

- Privacy policy URL and support URL / contact email.
- "Remove Ads" price (chosen in App Store Connect; these texts never state a price).
- Real AdMob IDs (docs/requests/ajan6.md, section 3).
