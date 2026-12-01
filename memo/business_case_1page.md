# Business case: cutting the cost of returns

**Author:** Isabel Willy · **Data:** `bigquery-public-data.thelook_ecommerce`, queried 18 Nov 2026 · Full memo and evidence: `business_case.md`

**Problem.** Of 63,387 items delivered since Jan 2019, **18,265 were returned: a 28.8% return rate**, worth **~$1.07M in returned revenue** (~$139k and ~2,370 returns a year). The often-quoted 10% understates this almost threefold, because it divides by all items, including cancelled and undelivered ones that could never be returned.

**Root cause.** **No single segment drives the return rate**: it sits at about 29% everywhere. I tested six dimensions, and none differs from the average by more than chance would explain.

| Dimension | Return-rate range | Verdict |
|---|---|---|
| Category (26) | 27.4% – 30.7% | None significant after correcting for 26 tests |
| Brand (in Outerwear) | 20.0% – 33.6% | None significant; worst 7 = only 22 extra returns |
| Price band · DC (10) · Channel (5) · Dept | 27.9% – 29.9% | Not significant |

Two things *do* stand out:

- **The cost is concentrated, even though the rate is not.** Outerwear & Coats and Jeans return at average rates but carry **24% of returned revenue**: $117 per return, against $59 overall.
- **Slow delivery is the one lead.** Items delivered in 6+ days return at 30.0%, against 28.4% for under 4 days (+1.6 pp, z ≈ 2.3). After many comparisons, I treat this as a hypothesis, not a cause.

The data has **no return-reason field**, so it cannot say *why* customers return. That gap, not a segment, blocks a true root cause.

**Recommendation.**
1. **Make return-reason codes mandatory** (size/fit, damaged, late, not as described, changed mind). Owner: Returns / CX. Low cost, and the prerequisite for any confirmed root cause.
2. **Prioritise by value, not rate.** Start with Outerwear & Jeans, where each prevented return saves twice the average; pilot the fix reason codes point to (likely fit, e.g. a size guide).
3. **Don't fund faster shipping yet.** Revisit if "arrived late" turns out to be a material share.
4. **Track weekly:** return rate, returned-revenue share, and rate by delivery band.

**Impact (per year).**

| Lever | Assumption | Returns avoided | Revenue retained |
|---|---|---|---|
| Faster delivery for slow orders | 6+ day orders return like < 4 day | ~12 | ~$700 |
| Fit fix, Outerwear & Jeans | rate −1 / −3 / −5 pp | 10 / 29 / 49 | $1.1k / $3.4k / $5.7k |
| Catalogue-wide (for scale) | rate −1 pp | ~82 | ~$4.8k |

Small in absolute terms because the store is small (~8,200 delivered items a year). A 3 pp cut on the two categories retains ~2.5% of all returned revenue from 12% of items.

**Risks.** Synthetic data (the method transfers, the numbers don't) · correlation, not causation · a 1.6 pp effect needs ~12,500 orders per group to test · whole-order returns blur product differences · latest 14 days excluded for return lag.

**Next steps.** (1) Agree reason codes with Returns / CX and add them to the returns form. (2) After 8 weeks, re-run the drill-down by reason for Outerwear & Jeans. (3) Add a delivery-band view to the weekly dashboard.
