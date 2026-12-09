## Headline
Five of eight Focus SKUs fall below our 80% coverage rule—needing **2,117 extra weekly units**—as commitments (**33,170 units/week**) trail our stock-out-adjusted plan (**33,656 units/week**).

## Context
We are reviewing weeks 89–92 commitments before the festive window opens. Across 20 active SKUs, committed vs planned weekly orders are 33,170 vs 33,656 units (-486, -1.4%). Category committed vs planned orders show shortfalls in Sweets & Mithai (9,800 vs 10,290; -4.8%) and Pooja & Decor (7,030 vs 7,356; -4.4%), while Dry Fruits & Gifting (6,090 vs 5,894; +3.3%) and Snacks & Beverages (10,250 vs 10,116; +1.3%) exceed plan. Stock-out incidence rises from 6.01% in regular weeks (101/1,680 SKU-weeks) to 22.50% in festive weeks (18/80 SKU-weeks).

## Insight
Three Focus SKUs pass the 80% rule: Dates (94.0%), Cashew Nuts (83.9%), and Potato Chips (82.2%). Five face stock-out risk: Ghee (26.0%), Kaju Katli (29.0%), Incense Sticks (47.1%), Cola (66.2%), and Diya Set (74.0%). Hold-back checks (weeks 73–84 baseline vs weeks 85–88 actuals) show tight category gaps (-3.37% to +2.12%). Zero Focus SKUs trigger `shape_flag` (`OK`; max gap 0.43 SD on Ghee), supporting the bell-curve assumption.

## Recommendation
- **Increase** Sweets & Mithai orders by **1,312 weekly units** (+777 Ghee; +535 Kaju Katli) — *Sweets & Mithai Lead*, due **Week 88**.
- **Raise** Pooja & Decor orders by **556 weekly units** (+429 Incense Sticks; +127 Diya Set) — *Pooja & Decor Lead*, due **Week 88**.
- **Top up** Cola 2 L by **249 weekly units** — *Snacks & Beverages Lead*, due **Week 88**.
- **Set** a manual order for new SKU 21 (Millet Ladoo Gift Box) — *Sweets & Mithai Lead*, due **Week 88**.

## Limitations
1. **Unobserved lost sales during stock-outs:** Weeks with `stockout_days > 0` were excluded when computing baselines and uplifts rather than imputed; if stock-outs correlated with unmeasured demand surges, true unconstrained demand could differ from clean-week averages (cause unknown).
2. **Single prior festive cycle and category-level uplift pooling:** Category uplifts rely on four festive weeks from one prior year (weeks 37–40) averaged across SKUs in each category; individual SKUs may experience stronger or weaker festive spikes than their category average (cause unknown).
3. **Proportional variance and normality assumptions:** Scaling baseline standard deviation by category uplift (`planned_sd = sd * category_uplift`) and applying `NORM.DIST` assumes festive demand is normally distributed with constant coefficient of variation, which may understate tail risk if festive demand is right-skewed or capped by supply constraints.
4. **Zero historical data for SKU 21:** Millet Ladoo Gift Box 300 g has no historical sales rows and an unconfirmed lead time (`NULL`), preventing statistical baseline or coverage estimation.
