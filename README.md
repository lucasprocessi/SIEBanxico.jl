# 🇲🇽 SIEBanxico.jl

**A Julia client for Banco de México’s Sistema de Información Económica (SIE) API**  
Download economic and financial time series directly as `DataFrame`s, with full metadata available in English or Spanish.

---

## 📦 Overview

`SIEBanxico.jl` provides an idiomatic Julia interface to the **Banco de México SIE REST API**, allowing you to:

- Retrieve time series data (`getSeriesData`)
- Combine multiple series into one DataFrame (`getSeriesDataFrame`)
- Access series metadata (`getSeriesMetaData`)
- Get the most recent published value (`getSeriesCurrentValue`)

This package is a Julia adaptation of the original Python package **[Banxico-SIE](https://github.com/chekecocol/siebanxico)**  
by **Ezequiel Piedras Romero (Banco de México)**, rewritten and maintained in Julia by **Lucas Processi**.

---

## ⚙️ Installation

At the Julia REPL:

```julia
using Pkg
Pkg.add(url="https://github.com/yourusername/SIEBanxico.jl")
```

or if you have the source locally:

```julia
Pkg.develop(path="path/to/SIEBanxico")
```

---

## 🚀 Quick Start

```julia
using SIEBanxico, Dates

# Initialize client
client = SIEBanxicoClient("your_64_character_token_here", locale="en")

# Fetch a single time series
df = getSeriesData(client, "SF43718"; startDate="2024-01-01", endDate="2024-12-31")

# Retrieve metadata for multiple series
meta = getSeriesMetaData(client, ["SF43718", "SF60653"])

# Get the latest available value of a series
latest = getSeriesCurrentValue(client, "SF43718")

# Merge several series into one DataFrame
merged = getSeriesDataFrame(client, ["SF43718", "SF60653"], "2024-01-01", "2024-12-31", Month(1))
```

---

## 💡 Usage Examples

### 1️⃣ Download one series

```julia
series = getSeriesData(client, "SF43718"; startDate="2024-01-01", endDate="2024-06-30")
first(series, 5)
```

| date | SF43718 |
|------|----------|
| 2024-01-01 | 10.25 |
| 2024-02-01 | 10.43 |
| 2024-03-01 | 10.68 |

### 2️⃣ Combine multiple series

```julia
ids = ["SF43718", "SF60653"]
panel = getSeriesDataFrame(client, ids, "2024-01-01", "2024-12-31", Month(1))
```

### 3️⃣ Retrieve metadata

```julia
meta = getSeriesMetaData(client, "SF43718")
println(meta)
```

| id | description | start_date | end_date | periodicity | type | unit | versioned |
|----|--------------|-------------|-----------|--------------|------|------|-----------|
| SF43718 | TIIE 28 days | 2008-01-01 | 2025-11-01 | Daily | Rate | Percent | false |

### 4️⃣ Get the most recent value

```julia
latest = getSeriesCurrentValue(client, "SF43718")
```

| date | data | id | description |
|------|------|----|-------------|
| 2025-11-08 | 11.25 | SF43718 | TIIE 28 days |

### 5️⃣ Use Spanish locale

```julia
client_es = SIEBanxicoClient("your_token_here", locale="es")
datos = getSeriesData(client_es, "SF43718"; startDate="2024-01-01", endDate="2024-12-31")
```

---

## 🌐 Locale Support

The API supports two languages:
- `"en"` → English  
- `"es"` → Spanish  

---

## 🔐 API Token

Get your free token at [https://www.banxico.org.mx/SieAPIRest/service/v1/](https://www.banxico.org.mx/SieAPIRest/service/v1/).

---

## 🧩 Dependencies

- [HTTP.jl](https://github.com/JuliaWeb/HTTP.jl)  
- [JSON3.jl](https://github.com/quinnj/JSON3.jl)  
- [DataFrames.jl](https://github.com/JuliaData/DataFrames.jl)  
- [Dates](https://docs.julialang.org/en/v1/stdlib/Dates/)  

---

## 🧑‍💻 Authors & Acknowledgments

**Original Python version:**  
Ezequiel Piedras Romero – [Banxico-SIE](https://github.com/chekecocol/siebanxico)  
© Banco de México, MIT License

**Julia port and maintenance:**  
Lucas Processi

---

## 📜 License

MIT License © 2025  
Based on original work by Ezequiel Piedras Romero (Banco de México)  
Julia translation by Lucas Processi

---

**SIEBanxico.jl** — bringing Banxico’s economic data to Julia’s data ecosystem 🇲🇽📊
