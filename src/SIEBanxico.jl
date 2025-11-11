###############################################################
#  SIEBanxico.jl
#  ------------------------------------------------------------
#  Julia client for Banco de México's Sistema de Información
#  Económica (SIE) REST API.
#
#  Description:
#  This package enables downloading economic and financial
#  time series hosted on Banco de México's SIE directly as
#  time-indexed DataFrames. Metadata is available in both
#  English and Spanish.
#
#  Original Python version:
#  - Package name: Banxico-SIE
#  - Author: Ezequiel Piedras Romero (epiedrasr@banxico.org.mx)
#  - License: MIT License
#  - Homepage: https://github.com/chekecocol/siebanxico
#
#  Julia adaptation:
#  - Author: Lucas Duarte Processi (Financial Risk Academy)
#  - Version: 1.0.0
#
#  Dependencies:
#    - HTTP.jl        → For REST API requests
#    - JSON3.jl       → For parsing API responses
#    - DataFrames.jl  → For tabular data structures
#    - Dates          → For time-series and date handling
#
#  Keywords:
#  Banxico, Banco de México, Sistema de Información Económica,
#  SIE, economic data, financial time series, Julia
###############################################################

module SIEBanxico

using HTTP, JSON3, DataFrames, Dates

# ------------------------------------------------------------
# Exported symbols (public API)
# ------------------------------------------------------------
export SIEBanxicoClient, getSeriesData, getSeriesMetaData, getSeriesCurrentValue, getSeriesDataFrame


###############################################################
# Struct Definition: SIEBanxicoClient
###############################################################
"""
    SIEBanxicoClient(token::String; locale::String="en")

Create a client for the Banxico SIE REST API.

# Arguments
- `token::String`: 64-character API key provided by Banxico.
- `locale::String`: Language for results, `"en"` or `"es"`.
"""
mutable struct SIEBanxicoClient
    token::String
    locale::String
    api_base_url::String
    function SIEBanxicoClient(token::String; locale::String="en")
        # Validate API token and locale
        length(token) == 64 || error("API token must be 64 characters long.")
        locale ∈ ["en","es"] || error("Locale must be 'en' or 'es'.")
        new(token, locale, "https://www.banxico.org.mx/SieAPIRest/service/v1/")
    end
end


###############################################################
# Internal helper: _verify_idSeries
# Converts a single string or a list of strings into a comma-
# separated string, compatible with the Banxico API endpoint.
###############################################################
function _verify_idSeries(idSeries)
    if isa(idSeries, String)
        return idSeries
    elseif isa(idSeries, Vector{String})
        return join(idSeries, ",")
    else
        error("idSeries must be a String or Vector{String}")
    end
end


###############################################################
# getSeriesData
# ------------------------------------------------------------
# Fetches one time series by its `idSeries` identifier.
# Returns a DataFrame indexed by date.
#
# Equivalent to Python method:
#   getSeriesData(self, idSeries, startDate=None, endDate=None)
###############################################################
function getSeriesData(client::SIEBanxicoClient, idSeries::String; startDate=nothing, endDate=nothing)
    url = isnothing(startDate) || isnothing(endDate) ?
        "$(client.api_base_url)series/$idSeries/datos?token=$(client.token)&locale=$(client.locale)" :
        "$(client.api_base_url)series/$idSeries/datos/$startDate/$endDate?token=$(client.token)&locale=$(client.locale)"

    response = HTTP.get(url)
    response.status == 200 || error("SIE returned error code $(response.status)")

    jsonData = JSON3.read(String(response.body))
    data = jsonData["bmx"]["series"][1]
    records = data["datos"]
    title = data["titulo"]
    idSerie = data["idSerie"]

    df = DataFrame(date = Date[], dato = Float64[])
    for rec in records
        try
            push!(df, (Date(rec["fecha"], dateformat"dd/mm/yyyy"), parse(Float64, replace(rec["dato"], "," => ""))))
        catch
            # Skip malformed or non-numeric records
        end
    end

    rename!(df, :dato => Symbol(idSerie))
    return df
end


###############################################################
# getSeriesMetaData
# ------------------------------------------------------------
# Returns the metadata for one or more series, including
# frequency, units, and data coverage.
#
# Equivalent to Python method:
#   getSeriesMetaData(self, idSeries)
###############################################################
function getSeriesMetaData(client::SIEBanxicoClient, idSeries)
    ids = _verify_idSeries(idSeries)
    url = "$(client.api_base_url)series/$ids?token=$(client.token)&locale=$(client.locale)"
    response = HTTP.get(url)
    response.status == 200 || error("SIE returned error code $(response.status)")

    jsonData = JSON3.read(String(response.body))
    series = jsonData["bmx"]["series"]

    rows = DataFrame()
    for s in series
        push!(rows, (
            id = s["idSerie"],
            description = s["titulo"],
            start_date = s["fechaInicio"],
            end_date = s["fechaFin"],
            periodicity = s["periodicidad"],
            type = s["cifra"],
            unit = s["unidad"],
            versioned = s["versionada"]
        ))
    end
    return rows
end


###############################################################
# getSeriesCurrentValue
# ------------------------------------------------------------
# Retrieves the latest available observation for one or
# more series.
#
# Equivalent to Python method:
#   getSeriesCurrentValue(self, idSeries)
###############################################################
function getSeriesCurrentValue(client::SIEBanxicoClient, idSeries)
    ids = _verify_idSeries(idSeries)
    url = "$(client.api_base_url)series/$ids/datos/oportuno?token=$(client.token)&locale=$(client.locale)"
    response = HTTP.get(url)
    response.status == 200 || error("SIE returned error code $(response.status)")

    jsonData = JSON3.read(String(response.body))
    series = jsonData["bmx"]["series"]

    df = DataFrame()
    for s in series
        rec = s["datos"][1]
        push!(df, (
            date = rec["fecha"],
            data = rec["dato"],
            id = s["idSerie"],
            description = s["titulo"]
        ))
    end
    return df
end


###############################################################
# getSeriesDataFrame
# ------------------------------------------------------------
# Downloads multiple series with identical frequency and
# merges them into a single time-indexed DataFrame.
#
# Equivalent to Python method:
#   getSeriesDataFrame(self, idSeries, periodicity, startDate, endDate)
###############################################################
function getSeriesDataFrame(client::SIEBanxicoClient, idSeries::Vector{String}, startDate::String, endDate::String, periodicity::Period)
    dates = collect(Date(startDate):periodicity:Date(endDate))
    df = DataFrame(date = dates)
    for id in idSeries
        series = getSeriesData(client, id; startDate=startDate, endDate=endDate)
        df = outerjoin(df, series, on=:date)
    end
    return df
end


end # module
