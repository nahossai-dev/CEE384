"""
Name trend analysis for "Nabhan" using the real SSA national baby-names
data in ./names (yob1880.txt ... yob2025.txt, columns: name, sex, count).

This is a Python re-implementation of PART 7 of analyzing_names2026.m
(name trend over time) and of transition.m (names that flipped from
mostly-Male to mostly-Female or vice versa), used here to actually
generate plots since MATLAB isn't available in this environment.
"""

from pathlib import Path
import re
import pandas as pd
import matplotlib.pyplot as plt

DATA_DIR = Path(__file__).parent / "names"
OUT_DIR = Path(__file__).parent / "plots"
OUT_DIR.mkdir(exist_ok=True)

YOUR_NAME = "Nabhan"

# ---------------------------------------------------------------------
# 1) Load every yobYYYY.txt into one long table: name, sex, count, year
# ---------------------------------------------------------------------
frames = []
for f in sorted(DATA_DIR.glob("yob*.txt")):
    year = int(re.match(r"yob(\d{4})\.txt", f.name).group(1))
    df = pd.read_csv(f, header=None, names=["name", "sex", "count"])
    df["year"] = year
    frames.append(df)

data = pd.concat(frames, ignore_index=True)
years = sorted(data["year"].unique())

# ---------------------------------------------------------------------
# 2) PART 7 equivalent — trend for YOUR_NAME across all years
# ---------------------------------------------------------------------
mask = data["name"].str.lower() == YOUR_NAME.lower()
name_rows = data[mask]

by_year_sex = (
    name_rows.groupby(["year", "sex"])["count"].sum().unstack(fill_value=0)
)
by_year_sex = by_year_sex.reindex(years, fill_value=0)
for col in ("F", "M"):
    if col not in by_year_sex.columns:
        by_year_sex[col] = 0
total_count = by_year_sex["F"] + by_year_sex["M"]

# yearly totals per sex, for % of births
totals_per_year_sex = data.groupby(["year", "sex"])["count"].sum().unstack(fill_value=0)
totals_per_year_sex = totals_per_year_sex.reindex(years, fill_value=0)
female_pct = 100 * by_year_sex["F"] / totals_per_year_sex["F"].replace(0, 1)
male_pct = 100 * by_year_sex["M"] / totals_per_year_sex["M"].replace(0, 1)

print(f"----- '{YOUR_NAME}' over time -----")
summary = pd.DataFrame(
    {"year": years, "female": by_year_sex["F"].values, "male": by_year_sex["M"].values,
     "total": total_count.values}
)
nonzero = summary[summary["total"] > 0]
print(nonzero.to_string(index=False))
print(f"\nFirst year seen: {int(nonzero['year'].min())}  "
      f"Last year seen: {int(nonzero['year'].max())}  "
      f"Total births across all years: {int(total_count.sum())}")

# Plot 1: total count over time (all sexes)
plt.figure(figsize=(9, 4.5))
plt.plot(years, total_count.values, "-o", markersize=3, linewidth=1.5)
plt.title(f"Total babies named '{YOUR_NAME}' (all sexes), SSA data 1880-{years[-1]}")
plt.xlabel("Year")
plt.ylabel("Count")
plt.grid(True, alpha=0.4)
plt.tight_layout()
plt.savefig(OUT_DIR / "nabhan_total_count.png", dpi=150)
plt.close()

# Plot 2: female vs male counts over time
plt.figure(figsize=(9, 4.5))
plt.plot(years, by_year_sex["F"].values, "-s", markersize=3, linewidth=1.5, label="Female")
plt.plot(years, by_year_sex["M"].values, "-^", markersize=3, linewidth=1.5, label="Male")
plt.title(f"'{YOUR_NAME}' by sex (counts)")
plt.xlabel("Year")
plt.ylabel("Count")
plt.legend()
plt.grid(True, alpha=0.4)
plt.tight_layout()
plt.savefig(OUT_DIR / "nabhan_by_sex_count.png", dpi=150)
plt.close()

# Plot 3: percent of that year's births, by sex
plt.figure(figsize=(9, 4.5))
plt.plot(years, female_pct.values, "-s", markersize=3, linewidth=1.5, label="Female %")
plt.plot(years, male_pct.values, "-^", markersize=3, linewidth=1.5, label="Male %")
plt.title(f"'{YOUR_NAME}' as a share of that year's births, by sex")
plt.xlabel("Year")
plt.ylabel("Percent of births")
plt.legend()
plt.grid(True, alpha=0.4)
plt.tight_layout()
plt.savefig(OUT_DIR / "nabhan_pct_of_births.png", dpi=150)
plt.close()

# ---------------------------------------------------------------------
# 3) transition.m equivalent — names that flipped Male <-> Female
# ---------------------------------------------------------------------
K = 5
OVERALL_MIN_TOTAL = 5000
MIN_YEAR_COUNT = 50

wide = (
    data.groupby(["name", "year", "sex"])["count"].sum().unstack(fill_value=0)
)
for col in ("F", "M"):
    if col not in wide.columns:
        wide[col] = 0
wide = wide.reset_index()
wide["total"] = wide["F"] + wide["M"]
wide = wide[wide["total"] >= MIN_YEAR_COUNT]
wide["male_share"] = wide["M"] / wide["total"]

overall_total = wide.groupby("name")["total"].sum()
eligible_names = overall_total[overall_total >= OVERALL_MIN_TOTAL].index

m_to_f, f_to_m = [], []
for nm in eligible_names:
    s = wide[wide["name"] == nm].sort_values("year")
    if len(s) < 2 * K:
        continue
    early_avg = s["male_share"].iloc[:K].mean()
    late_avg = s["male_share"].iloc[-K:].mean()
    row = dict(
        name=nm,
        early_start=int(s["year"].iloc[0]),
        late_end=int(s["year"].iloc[-1]),
        early_mshare=round(early_avg, 3),
        late_mshare=round(late_avg, 3),
        overall_total=int(s["total"].sum()),
    )
    if early_avg >= 0.8 and late_avg <= 0.2:
        m_to_f.append(row)
    elif early_avg <= 0.2 and late_avg >= 0.8:
        f_to_m.append(row)

m_to_f = pd.DataFrame(m_to_f).sort_values("overall_total", ascending=False)
f_to_m = pd.DataFrame(f_to_m).sort_values("overall_total", ascending=False)

print("\n===== Transition M -> F (early mostly-male, late mostly-female) =====")
print(m_to_f.head(20).to_string(index=False) if not m_to_f.empty else "None found.")
print("\n===== Transition F -> M (early mostly-female, late mostly-male) =====")
print(f_to_m.head(20).to_string(index=False) if not f_to_m.empty else "None found.")

m_to_f.to_csv(OUT_DIR / "transition_M_to_F.csv", index=False)
f_to_m.to_csv(OUT_DIR / "transition_F_to_M.csv", index=False)

# Bonus plot: top 8 M->F transitioned names, male share over time
plt.figure(figsize=(9, 5))
for nm in m_to_f["name"].head(8):
    s = wide[wide["name"] == nm].sort_values("year")
    plt.plot(s["year"], 100 * s["male_share"], linewidth=1.5, label=nm)
plt.title("Top names that shifted from mostly-Male to mostly-Female")
plt.xlabel("Year")
plt.ylabel("Male share of births (%)")
plt.axhline(50, color="gray", linestyle="--", linewidth=1)
plt.legend(fontsize=8)
plt.grid(True, alpha=0.4)
plt.tight_layout()
plt.savefig(OUT_DIR / "transition_M_to_F_examples.png", dpi=150)
plt.close()

print(f"\nSaved plots and CSVs to {OUT_DIR}")
