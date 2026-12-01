# 🛒 Instacart 32M Product Pipeline & BI

> **Memory-Aware R Data Engineering & BI Workflow:** Aggregating **32,434,489** raw cart records into **49,677** product summaries on **4GB RAM** at **$0 cloud cost**, powering interactive Tableau Public analytics.

---

## 👨‍💻 1. Developer Profile

**Niaz Mohammad Shoyab**  
*Data Analyst & Pipeline Architect*  
*JU Archaeology to Modern Data Analytics — hands-on R workflows & memory-aware ETL.*

> *"Processing 20M–57M+ rows on ~2GB workable RAM with $0 cloud OpEx—turning hardware constraints into memory-aware data engineering."*

* **LinkedIn:** [linkedin.com/in/niaz-shoyab-495061b8](https://www.linkedin.com/in/niaz-shoyab-495061b8)
* **GitHub:** [github.com/talkmridul-bit](https://github.com/talkmridul-bit)
* **Email:** [talkmridul@gmail.com](mailto:talkmridul@gmail.com)

---

## 💻 2. Machine Spec & Hardware Constraints

This pipeline was engineered and benchmarked on an entry-level local workstation without cloud clusters, distributed Spark nodes, or paid database instances:

| Component | Specification | Engineering Impact |
| :--- | :--- | :--- |
| **Processor** | Intel Core i3 @ 1.2GHz | Entry-level local processor tier requiring vectorized single-pass execution |
| **Total Physical RAM** | 4.0 GB | Strict physical memory ceiling requiring strict integer casting |
| **Workable Headroom** | ~2.0 GB Free | Remaining available RAM after Windows OS overhead |
| **Cloud Infrastructure** | Zero Cloud ($0 OpEx) | 100% offline local disk CSV ingestion, processing, and BI export |

---

## 🏗️ 3. System Architecture

To prevent out-of-memory crashes when aggregating 32.43M+ rows on a 4GB machine, the pipeline enforces explicit 32-bit integer type casting, single-pass deduplication, and product-level grouping—compressing row volume by **99.85%** before exporting to Tableau Public:

```text
┌──────────────────────────────┐     ┌──────────────────────────────┐
│   01. INGEST                 │     │   02. CLEAN & DEDUPE         │
│ • read_csv() loads           │ ──▶ │ • Explicit integer casting   │
│   32,434,489 cart rows       │     │ • Filter nulls & valid flags │
└──────────────────────────────┘     └──────────────┬───────────────┘
                                                    │
┌──────────────────────────────┐     ┌──────────────▼───────────────┐
│   04. BI CSV EXPORT          │     │   03. PRODUCT ROLLUP         │
│ • 49,677 rows × 4 columns    │ ◀── │ • Group by product_id        │
│ • 99.85% row compression     │     │ • Sort by Total_Products     │
└──────────────────────────────┘     └──────────────────────────────┘
```

### Key Architectural Highlights
* **Input Volume:** `32,434,489` raw cart rows across 4 variables.
* **Compression Ratio:** `99.85%` row reduction (`32.43M+` rows rolled up into `49,677` unique product summaries).
* **Output Artifact:** `Inatacart_final_32M_product_data_pipeline.csv` (lightweight 4-column BI-ready dataset).

---

## ⚙️ 4. R Data Pipeline (`New_dataset_33M_Instacart_data_script.R`)

### Part 1: Raw Ingestion, Type Casting & Deduplication
Loads the 32.43M-row dataset, enforces memory-efficient integer casting across all four columns, filters out missing or invalid records, and deduplicates `(product_id, order_id)` pairs.

```r
library(tidyverse)
library(readr)

# Ingest 32.43M raw cart records
data_raw <- read_csv(file.choose())
data_raw
glimpse(data_raw)

# Type casting, validation filtering & deduplication
cleaned_instacart_32M_product_data <- data_raw %>%
  mutate(
    order_id = as.integer(order_id),
    product_id = as.integer(product_id),
    add_to_cart_order = as.integer(add_to_cart_order),
    reordered = as.integer(reordered)
  ) %>%
  filter(
    add_to_cart_order > 0 & reordered %in% c(0, 1),
    !is.na(order_id), !is.na(product_id),
    !is.na(add_to_cart_order), !is.na(reordered)
  ) %>%
  distinct(product_id, order_id, .keep_all = TRUE) %>%
```

### Part 2: Product Rollup, Sorting & CSV Export
Aggregates cumulative cart placement order, total reorders, and total order volume per `product_id` (`49,677` unique SKUs), sorts descending by popularity, and exports the clean BI table.

```r
  group_by(product_id) %>%
  summarise(
    Total_add_to_cart = sum(add_to_cart_order),
    Total_Reordered = sum(reordered),
    Total_Products = n(),
    .groups = 'drop'
  ) %>%
  arrange(desc(Total_Products))

cleaned_instacart_32M_product_data
glimpse(cleaned_instacart_32M_product_data)

write.csv(
  cleaned_instacart_32M_product_data,
  'Inatacart_final_32M_product_data_pipeline.csv',
  row.names = FALSE
)
getwd()
```

---

## 📊 5. Live RStudio Console Telemetry & Global Environment

Captured directly from the live RStudio (`R 4.6.1`) session running in `C:/Users/user/Documents`:

### Resource & Environment Telemetry
* **Active RStudio Memory Footprint:** `730 MiB` (completed with **0 crashes** inside a 4GB system ceiling)
* **`data_raw`:** `32,434,489 obs. of 4 variables`
* **`cleaned_instacart_32M_product_data`:** `49,677 obs. of 4 variables`

### Console Output Preview
```text
> glimpse(cleaned_instacart_32M_product_data)
Rows: 49,677
Columns: 4
$ product_id        <int> 24852, 13176, 21137, 21903, 47209, 47766, 47626, 16797, ...
$ Total_add_to_cart <int> 2312794, 1933657, 1918661, 1797386, 1447034, 1139505, ...
$ Total_Reordered   <int> 398609, 315913, 205845, 186884, 170131, 134044, 106255, ...
$ Total_Products    <int> 472565, 379450, 264683, 241921, 213584, 176815, 152657, ...

> write.csv(cleaned_instacart_32M_product_data,
+           'Inatacart_final_32M_product_data_pipeline.csv',
+           row.names = FALSE)
> getwd()
[1] "C:/Users/user/Documents"
```

---

## 📈 6. Dashboard Metrics & KPIs (Tableau Public)

Visualized in **Tableau Public** (`Instacart_final_32M_product_data_dashboard`) across **49,677 marks**:

| KPI Metric | Value | Description |
| :--- | :--- | :--- |
| **Total Products (Cart Volume)** | `32,434,489` (`32.43M`) | Total deduplicated product order instances processed |
| **Total Add to Cart Sum** | `270.86M` | Cumulative add-to-cart sequence weight across all orders |
| **Total Reordered Volume** | `19.13M` | Total repeat purchase events (~59.0% overall reorder rate) |
| **Unique Rolled-Up SKUs** | `49,677` | Distinct `product_id` entities rendered on dashboard |
| **#1 Top SKU (`product_id: 24852`)** | `472,565` orders / `398,609` reorders | Highest-demand staple SKU (`84.35%` reorder velocity) |
| **#2 Top SKU (`product_id: 13176`)** | `379,450` orders / `315,913` reorders | Second highest-volume staple SKU (`83.26%` reorder velocity) |

> **Technical Note:** *"Since this dashboard scales across 32+ million raw records processed entirely locally on a $0 budget, the visualizations naturally reflect the sheer volume and granularity of the dataset."*

---

## 💡 7. Actionable Insights & Business Takeaways

* **Reorder Velocity Optimization:** Top staple SKUs (`24852` and `13176`) maintain **>83% reorder rates**, demonstrating predictable recurring demand that should anchor automated inventory replenishment and subscription bundles.
* **Cart Placement Intelligence:** Comparing `Total_add_to_cart` against `Total_Products` reveals which items shoppers add first as primary basket drivers versus late-cart impulse additions.
* **Zero-Cloud BI Scalability:** Compressing `32.43M` raw rows into a clean `49,677 × 4` CSV enables smooth interactive treemaps and correlation trendlines in Tableau Public without cloud warehouse compute costs.
* **Business Takeaway:** Prioritize stock availability and prime digital shelf placement for high-frequency reordered staple SKUs to protect basket conversion.
* **Engineering Takeaway:** Enforcing explicit 32-bit integer casting (`as.integer()`) and pre-aggregating before BI export allows 32M+ row pipelines to execute in just **730 MiB RAM** at **$0 cloud OpEx**.