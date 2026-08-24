# Pseudocode

Data source: SSA national baby-names files `names/yobYYYY.txt`, each row
`name, sex, count` (no header), one file per birth year.

## 1. How has your name done over the years?

```
INPUT: yourName, dataFolder containing yobYYYY.txt for each year
OUTPUT: per-year total/female/male counts, and plots

years <- all years found in dataFolder (sorted)
totalCount, femaleCount, maleCount <- arrays of zeros, one slot per year
femaleBirths, maleBirths <- arrays of zeros (year totals, for percentages)

FOR each year y in years:
    T <- read yob{y}.txt as rows of (name, sex, count)
    rows <- all rows in T where lower(name) == lower(yourName)

    totalCount[y]  <- sum(count over rows)
    femaleCount[y] <- sum(count over rows where sex == "F")
    maleCount[y]   <- sum(count over rows where sex == "M")

    femaleBirths[y] <- sum(count over T where sex == "F")   // all names
    maleBirths[y]   <- sum(count over T where sex == "M")   // all names
END FOR

femalePct[y] <- 100 * femaleCount[y] / femaleBirths[y]  for each year
malePct[y]   <- 100 * maleCount[y]   / maleBirths[y]     for each year

PLOT totalCount vs years                        // overall popularity
PLOT femaleCount, maleCount vs years             // split by sex
PLOT femalePct, malePct vs years                 // share of that year's births
```

## 2. Which names transitioned from mostly-Male to mostly-Female (or the reverse)?

```
INPUT: dataFolder containing yobYYYY.txt for each year
PARAMETERS:
    K                  <- 5     // years averaged at the start and end of a name's timeline
    overallMinTotal    <- 5000  // ignore names with too few births overall
    minYearCount       <- 50    // ignore (name, year) slices that are too small/noisy

OUTPUT: list of names that flipped Male <-> Female, with the years/shares involved

D <- concatenate every yob{y}.txt into one big table of (name, year, sex, count)

W <- aggregate D by (name, year): columns F = sum count where sex==F,
                                            M = sum count where sex==M
W.total <- W.F + W.M
DROP rows of W where total < minYearCount

W.maleShare <- W.M / W.total          // fraction male, per (name, year)

overallTotal[name] <- sum(total) over all years for that name
KEEP only names where overallTotal[name] >= overallMinTotal

results <- empty list

FOR each remaining distinct name:
    S <- rows of W for this name, sorted by year
    IF S has fewer than 2*K yearly entries: SKIP (not enough history)

    earlyAvg <- mean(maleShare) over the first K years of S
    lateAvg  <- mean(maleShare) over the last K years of S

    IF earlyAvg >= 0.8 AND lateAvg <= 0.2:
        record name as "Male -> Female" transition
    ELSE IF earlyAvg <= 0.2 AND lateAvg >= 0.8:
        record name as "Female -> Male" transition
END FOR

SORT each result list by overallTotal, descending
PRINT / PLOT the top results (male share vs year, one line per name)
```
