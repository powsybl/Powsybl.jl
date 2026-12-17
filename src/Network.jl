# Copyright (c) 2025, RTE (http://www.rte-france.com)
# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.
# SPDX-License-Identifier: MPL-2.0

module Network
  using ..LibPowsybl
  using CxxWrap
  using DataFrames

  mutable struct NetworkHandle
    handle::LibPowsybl.JavaHandle
    id::String
    name::String
    source_format::String
    forecast_distance::Int32
    case_date::Float64
    # Whether element data is read in per-unit, and the apparent power in MVA it is
    # relative to. Both are settable: `network.per_unit = true`.
    per_unit::Bool
    nominal_apparent_power::Float64
  end

  # A network reads in physical units against a 100 MVA base until told otherwise.
  NetworkHandle(handle, id, name, source_format, forecast_distance, case_date) =
    NetworkHandle(handle, id, name, source_format, forecast_distance, case_date, false, 100.0)

  function get_network_metadata(network::NetworkHandle)
      return LibPowsybl.get_network_metadata(network.handle)
  end

  function get_network_import_formats()
      return [String(format) for format in LibPowsybl.get_network_import_formats()]
  end

  function get_network_export_formats()
      return [String(format) for format in LibPowsybl.get_network_export_formats()]
  end

  function get_network_available_post_processors()
      return [String(processor) for processor in LibPowsybl.get_network_available_post_processors()]
  end

  function get_extensions_names()
      return [String(extension_name) for extension_name in LibPowsybl.get_extensions_names()]
  end

  function get_elements(network::NetworkHandle, type::LibPowsybl.ElementType, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    filter_attributes = LibPowsybl.DEFAULT_ATTRIBUTES
    if all_attributes
      filter_attributes = LibPowsybl.ALL_ATTRIBUTES
    elseif !isempty(attributes)
      filter_attributes = LibPowsybl.SELECTION_ATTRIBUTES
    end

    if all_attributes && !isempty(attributes)
      throw("parameters \"all_attributes\" and \"attributes\" are mutually exclusive")
    end
    series_array = LibPowsybl.create_network_elements_series_array(network.handle, type, StdVector{StdString}(attributes), filter_attributes, network.per_unit, network.nominal_apparent_power)
    return create_dataframe_from_series_array(series_array)
  end


  function get_buses(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.BUS, all_attributes, attributes)
  end

  function get_bus_breaker_view_buses(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.BUS_FROM_BUS_BREAKER_VIEW, all_attributes, attributes)
  end

  function get_generators(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.GENERATOR, all_attributes, attributes)
  end

  function get_batteries(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.BATTERY, all_attributes, attributes)
  end

  function get_lines(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.LINE, all_attributes, attributes)
  end

  function get_2_windings_transformers(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.TWO_WINDINGS_TRANSFORMER, all_attributes, attributes)
  end

  function get_3_windings_transformers(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.THREE_WINDINGS_TRANSFORMER, all_attributes, attributes)
  end

  function get_shunt_compensators(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.SHUNT_COMPENSATOR, all_attributes, attributes)
  end

  function get_non_linear_shunt_compensator_sections(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.NON_LINEAR_SHUNT_COMPENSATOR_SECTION, all_attributes, attributes)
  end

  function get_linear_shunt_compensator_sections(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.LINEAR_SHUNT_COMPENSATOR_SECTION, all_attributes, attributes)
  end

  function get_boundary_lines(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.BOUNDARY_LINE, all_attributes, attributes)
  end

  function get_boundary_lines_generation(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.BOUNDARY_LINE_GENERATION, all_attributes, attributes)
  end

  function get_tie_lines(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.TIE_LINE, all_attributes, attributes)
  end

  function get_lcc_converter_stations(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.LCC_CONVERTER_STATION, all_attributes, attributes)
  end

  function get_vsc_converter_stations(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.VSC_CONVERTER_STATION, all_attributes, attributes)
  end

  function get_static_var_compensators(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.STATIC_VAR_COMPENSATOR, all_attributes, attributes)
  end

  function get_voltage_levels(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.VOLTAGE_LEVEL, all_attributes, attributes)
  end

  function get_busbar_sections(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.BUSBAR_SECTION, all_attributes, attributes)
  end

  function get_substations(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.SUBSTATION, all_attributes, attributes)
  end

  function get_hvdc_lines(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.HVDC_LINE, all_attributes, attributes)
  end

  function get_switches(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.SWITCH, all_attributes, attributes)
  end

  function get_ratio_tap_changer_steps(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.RATIO_TAP_CHANGER_STEP, all_attributes, attributes)
  end

  function get_phase_tap_changer_steps(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.PHASE_TAP_CHANGER_STEP, all_attributes, attributes)
  end

  function get_ratio_tap_changers(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.RATIO_TAP_CHANGER, all_attributes, attributes)
  end

  function get_phase_tap_changers(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.PHASE_TAP_CHANGER, all_attributes, attributes)
  end

  function get_reactive_capability_curve_points(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.REACTIVE_CAPABILITY_CURVE_POINT, all_attributes, attributes)
  end

  function get_aliases(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.ALIAS, all_attributes, attributes)
  end

  function get_identifiables(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.IDENTIFIABLE, all_attributes, attributes)
  end

  function get_injections(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.INJECTION, all_attributes, attributes)
  end

  function get_branches(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.BRANCH, all_attributes, attributes)
  end

  function get_terminals(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.TERMINAL, all_attributes, attributes)
  end

  function get_loads(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.LOAD, all_attributes, attributes)
  end

  function get_operational_limits(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}();
                                  show_inactive_sets::Bool = false)
    element_type = show_inactive_sets ? LibPowsybl.OPERATIONAL_LIMITS : LibPowsybl.SELECTED_OPERATIONAL_LIMITS
    return get_elements(network, element_type, all_attributes, attributes)
  end

  function get_grounds(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.GROUND, all_attributes, attributes)
  end

  function get_areas(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.AREA, all_attributes, attributes)
  end

  function get_areas_voltage_levels(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.AREA_VOLTAGE_LEVELS, all_attributes, attributes)
  end

  function get_areas_boundaries(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.AREA_BOUNDARIES, all_attributes, attributes)
  end

  function get_elements_properties(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.PROPERTIES, all_attributes, attributes)
  end

  function get_dc_lines(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.DC_LINE, all_attributes, attributes)
  end

  function get_dc_nodes(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.DC_NODE, all_attributes, attributes)
  end

  function get_dc_buses(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.DC_BUS, all_attributes, attributes)
  end

  function get_dc_grounds(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.DC_GROUND, all_attributes, attributes)
  end

  function get_voltage_source_converters(network::NetworkHandle, all_attributes::Bool = false, attributes::Vector{String} = Vector{String}())
    return get_elements(network, LibPowsybl.VOLTAGE_SOURCE_CONVERTER, all_attributes, attributes)
  end

  function get_extensions(network::NetworkHandle, extension_name::String, table_name::String = "")
    series_array = LibPowsybl.create_network_elements_extension_series_array(network.handle, extension_name, table_name)
    return create_dataframe_from_series_array(series_array)
  end

  function create_dataframe_from_series_array(series_array::CxxWrap.CxxWrapCore.SmartPointer{LibPowsybl.SeriesArray})
    try
      return GC.@preserve series_array create_dataframe_from_series_array(series_array[])
    finally
      LibPowsybl.release_series_array(series_array)
    end
  end

  function create_dataframe_from_series_array(array::Union{LibPowsybl.SeriesArray, CxxWrap.CxxWrapCore.CxxRef{LibPowsybl.SeriesArray}})
    myArray = LibPowsybl.as_array(array)
    df = DataFrame()
    for serie in myArray
      type = LibPowsybl.type(serie)
      name = LibPowsybl.name(serie)
      if type == 0
        # To avoid getting CxxWrap StdString type in the dataframe
        data = [String(cxx_str_elem) for cxx_str_elem in LibPowsybl.as_string_array(serie)]
      elseif type == 1
        data = copy(LibPowsybl.as_double_array(serie))
      elseif type == 2
        data = copy(LibPowsybl.as_int_array(serie))
      elseif type == 3
        # To avoid getting CxxWrap CxxBool type in the dataframe
        data = [Bool(cxx_bool_elem) for cxx_bool_elem in LibPowsybl.as_bool_array(serie)]
      else
        continue
      end
      df[!, name]=data
    end
    return df
  end

  function load(network_file::String, parameters::Dict{String, String} = Dict{String, String}(), postProcessors::Vector{String} = Vector{String}())::NetworkHandle
      handle = LibPowsybl.load(network_file, LibPowsybl.dict_to_string_string_map(parameters), StdVector{StdString}(postProcessors))
    return NetworkHandle(handle,
        LibPowsybl.id(handle),
        LibPowsybl.name(handle),
        LibPowsybl.source_format(handle),
        LibPowsybl.forecast_distance(handle),
        LibPowsybl.case_date(handle))
  end

  function save(network::NetworkHandle, network_file::String, format::String, parameters::Dict{String, String} = Dict{String, String}())
      LibPowsybl.save_network(network.handle, network_file, format, LibPowsybl.dict_to_string_string_map(parameters))
  end

  # ---------------------------------------------------------------------------
  # Import / export format metadata
  # ---------------------------------------------------------------------------

  """
      get_network_import_supported_extensions() -> Vector{String}

  Return the list of file extensions (e.g. `"xiidm"`, `"uct"`, `"raw"`) that can be
  used to import a network.
  """
  function get_network_import_supported_extensions()
    return [String(extension) for extension in LibPowsybl.get_network_import_supported_extensions()]
  end

  """
      get_import_parameters(format::String) -> DataFrame

  Return, as a DataFrame, the parameters supported by a given import `format`
  (for instance `"CGMES"`, `"PSS/E"`, `"UCTE"`). Each row describes a parameter with
  its name, description, type, default value and possible values.
  """
  function get_import_parameters(format::String)
    series_array = LibPowsybl.create_importer_parameters_series_array(format)
    return create_dataframe_from_series_array(series_array)
  end

  """
      get_export_parameters(format::String) -> DataFrame

  Return, as a DataFrame, the parameters supported by a given export `format`.
  See also [`get_import_parameters`](@ref).
  """
  function get_export_parameters(format::String)
    series_array = LibPowsybl.create_exporter_parameters_series_array(format)
    return create_dataframe_from_series_array(series_array)
  end

  # ---------------------------------------------------------------------------
  # Variant management
  # ---------------------------------------------------------------------------

  """
      get_variants_ids(network::NetworkHandle) -> Vector{String}

  Return the list of variant ids defined on the network. A network always has at
  least the initial variant.
  """
  function get_variants_ids(network::NetworkHandle)
    return [String(variant_id) for variant_id in LibPowsybl.get_variants_ids(network.handle)]
  end

  """
      get_working_variant_id(network::NetworkHandle) -> String

  Return the id of the currently active (working) variant of the network.
  """
  function get_working_variant_id(network::NetworkHandle)
    return String(LibPowsybl.get_working_variant_id(network.handle))
  end

  """
      clone_variant(network::NetworkHandle, src::String, variant::String; may_overwrite::Bool = true)

  Create a new variant `variant` by cloning the `src` variant. Cloning a variant lets
  you run several independent studies (e.g. contingencies) on the same network without
  altering the base case.
  """
  function clone_variant(network::NetworkHandle, src::String, variant::String; may_overwrite::Bool = true)
    LibPowsybl.clone_variant(network.handle, src, variant, may_overwrite)
    return nothing
  end

  # Series type codes returned by the metadata (match the reader in
  # create_dataframe_from_series_array): 0 = string, 1 = double, 2 = int, 3 = bool.
  function _infer_series_type(column)
    element_type = eltype(column)
    if element_type <: AbstractString
      return 0
    elseif element_type <: Bool
      return 3
    elseif element_type <: Integer
      return 2
    elseif element_type <: Real
      return 1
    else
      return 0
    end
  end

  # Columns gathered on the Julia side, already converted to the C type of their series,
  # then handed to C++ in a single `create_dataframe` call.
  struct _Columns
    values::Vector{Any}
    names::Vector{String}
    types::Vector{Cint}
    is_index::Vector{Cint}
  end
  _Columns() = _Columns(Any[], String[], Cint[], Cint[])

  function _to_c_dataframe(columns::_Columns)
    return LibPowsybl.create_dataframe(columns.values, StdVector{StdString}(columns.names),
                                       StdVector{Cint}(columns.types), StdVector{Cint}(columns.is_index))
  end

  # Build the C dataframe for one schema (`metadata`, a collection of
  # `LibPowsybl.SeriesMetadata` as returned by the `get_network_*_metadata` functions) from
  # the user's columns, like pypowsybl's `_create_c_dataframe`.
  function _create_c_dataframe(kwargs, metadata)
    columns = _Columns()
    type_by_name = Dict{String, Int}()
    ordered_names = String[]
    index_names = Set{String}()
    for series in metadata
      column_name = String(LibPowsybl.name(series))
      type_by_name[column_name] = Int(LibPowsybl.type(series))
      push!(ordered_names, column_name)
      if LibPowsybl.is_index(series)
        push!(index_names, column_name)
      end
    end

    declared = !isempty(ordered_names)

    implied_index = isempty(index_names) && declared
    if implied_index
      push!(index_names, ordered_names[1])
    end

    supplied = collect(kwargs)
    provided = [entry for entry in supplied if entry.second !== nothing]

    if isempty(supplied)
      return _to_c_dataframe(_add_empty_index!(columns, index_names, type_by_name))
    end

    provided_names = Set(String(key) for (key, _) in provided)

    if declared
      for column_name in provided_names
        if !haskey(type_by_name, column_name)
          throw(ArgumentError("no column named \"$column_name\" for this dataframe; " *
                              "expected one of: " * join(ordered_names, ", ")))
        end
      end
    end

    if !implied_index
      for column_name in index_names
        if !(column_name in provided_names)
          throw(ArgumentError("no data provided for index column \"$column_name\""))
        end
      end
    end

    if isempty(provided)
      return _to_c_dataframe(_add_empty_index!(columns, index_names, type_by_name))
    end

    row_count = _column_length(first(provided).second)
    for (key, value) in provided
      size = _column_length(value)
      if size != row_count
        throw(ArgumentError("all arguments must have the same size, got size $size for " *
                            "series \"$(String(key))\", expected $row_count"))
      end
    end

    for (key, value) in provided
      column_name = String(key)
      column = value isa AbstractVector ? collect(value) : [value]
      type_code = get(type_by_name, column_name, _infer_series_type(column))
      _add_series!(columns, column_name, column_name in index_names, type_code, column)
    end
    return _to_c_dataframe(columns)
  end

  _column_length(value) = value isa AbstractVector ? length(value) : 1

  # One C dataframe per entry of a creation schema (`frames_metadata`, one collection of
  # `SeriesMetadata` per dataframe), taking the columns from `column_sets`. Missing trailing
  # column sets are sent as empty dataframes. When the schema is unavailable, a single
  # dataframe is still built so the provided columns are sent rather than silently dropped.
  function _create_c_dataframes(frames_metadata, column_sets)
    frames = isempty(frames_metadata) ? [()] : frames_metadata
    dataframes = [_create_c_dataframe(_column_pairs(i <= length(column_sets) ? column_sets[i] : (;)), metadata)
                  for (i, metadata) in enumerate(frames)]
    return StdVector(dataframes)
  end

  function _add_empty_index!(columns::_Columns, index_names, type_by_name)
    for name in index_names
      _add_series!(columns, name, true, get(type_by_name, name, 0), Int[])
    end
    return columns
  end

  function _add_series!(columns::_Columns, name, is_index, type_code, column)
    # Typed comprehensions, so that even an empty column has the exact element type that
    # create_dataframe checks for (String.(Int[]) would be a Vector{Union{}}).
    converted = if type_code == 0
      String[String(x) for x in column]
    elseif type_code == 1
      Float64[Float64(x) for x in column]
    elseif type_code == 2
      Cint[Cint(x) for x in column]
    elseif type_code == 3
      Cint[Cint(Bool(x)) for x in column]
    else
      throw(ArgumentError("unsupported series type $type_code for column \"$name\""))
    end
    push!(columns.values, converted)
    push!(columns.names, name)
    push!(columns.types, type_code)
    push!(columns.is_index, is_index)
    return columns
  end

  _column_pairs(columns::DataFrame) = [Symbol(name) => columns[!, name] for name in names(columns)]
  _column_pairs(columns) = pairs(columns)

  function _reject_mixed_input(kwargs)
    if !isempty(kwargs)
      throw(ArgumentError("provide the data in only one form: a DataFrame or keyword arguments"))
    end
    return nothing
  end

  """
      set_working_variant(network::NetworkHandle, variant::String)

  Set the working variant of the network. All subsequent reads and computations operate
  on this variant.
  """
  function set_working_variant(network::NetworkHandle, variant::String)
    LibPowsybl.set_working_variant(network.handle, variant)
    return nothing
  end

  """
      create_elements(network, element_type; kwargs...)

  Create network elements of the given `element_type` (a `LibPowsybl.ElementType`).
  Each keyword argument is a column of the creation dataframe; a value may be a scalar (one
  element) or a vector (several at once), and all the arguments of one call must have the
  same number of values. An argument left at `nothing` counts as not given. This is the
  generic entry point behind the `create_*` helpers below.
  """
  function create_elements(network::NetworkHandle, element_type::LibPowsybl.ElementType; kwargs...)
    return create_elements(network, element_type, Any[kwargs])
  end

  """
      create_elements(network, element_type, df::DataFrame)

  Create network elements from a `DataFrame`, one row per element and one column per attribute
  """
  function create_elements(network::NetworkHandle, element_type::LibPowsybl.ElementType, df::DataFrame; kwargs...)
    _reject_mixed_input(kwargs)
    return create_elements(network, element_type, Any[df])
  end

  """
      update_elements(network, element_type, df::DataFrame)

  Update network elements from a `DataFrame`. The index column (usually `id`) selects the
  elements, the other columns are the values to set.
  """
  function update_elements(network::NetworkHandle, element_type::LibPowsybl.ElementType, df::DataFrame; kwargs...)
    _reject_mixed_input(kwargs)
    return update_elements(network, element_type; _column_pairs(df)...)
  end

  """
      update_elements(network, element_type; kwargs...)

  Update existing network elements of the given `element_type`. The `id` column selects
  the elements; the other keyword columns are the values to set.
  """
  function update_elements(network::NetworkHandle, element_type::LibPowsybl.ElementType; kwargs...)
    c_df = _create_c_dataframe(kwargs, LibPowsybl.get_network_elements_dataframe_metadata(element_type))
    LibPowsybl.update_network_elements_with_series(network.handle, c_df, element_type, network.per_unit, network.nominal_apparent_power)
    return nothing
  end

  """
      remove_variant(network::NetworkHandle, variant::String)

  Remove a variant from the network.
  """
  function remove_variant(network::NetworkHandle, variant::String)
    LibPowsybl.remove_variant(network.handle, variant)
    return nothing
  end

  # ---------------------------------------------------------------------------
  # Network mutation
  # ---------------------------------------------------------------------------

  """
      remove_elements(network::NetworkHandle, element_ids::Vector{String})
      remove_elements(network::NetworkHandle, element_id::String)

  Remove one or several elements from the network given their ids.
  """
  function remove_elements(network::NetworkHandle, element_ids::Vector{String})
    LibPowsybl.remove_network_elements(network.handle, StdVector{StdString}(element_ids))
    return nothing
  end

  function remove_elements(network::NetworkHandle, element_id::String)
    return remove_elements(network, [element_id])
  end

  """
      update_switch_position(network::NetworkHandle, id::String, open::Bool) -> Bool

  Open (`open = true`) or close (`open = false`) the switch identified by `id`.
  Return `true` if the switch position was actually changed.
  """
  function update_switch_position(network::NetworkHandle, id::String, open::Bool)
    return LibPowsybl.update_switch_position(network.handle, id, open)
  end

  """
      update_connectable_status(network::NetworkHandle, id::String, connected::Bool, allowDisconnectors::Bool, allowFictitious::Bool) -> Bool

  Connect (`connected = true`) or disconnect (`connected = false`) the connectable
  identified by `id` (a load, generator, line, ...). Return `true` if the status was
  actually changed.
  """
  function update_connectable_status(network::NetworkHandle, id::String, connected::Bool, allowDisconnectors::Bool = false, allowFictitious::Bool = false)
    return LibPowsybl.update_connectable_status(network.handle, id, connected, allowDisconnectors, allowFictitious)
  end

  # Wrap a scalar filter value into a 1-element tuple so it can be iterated like a
  # collection. Strings must be wrapped explicitly, otherwise they iterate over chars.
  _as_collection(x::Union{Real, AbstractString}) = (x,)
  _as_collection(x) = x

  """
      get_elements_ids(network, type; nominal_voltages, countries,
                       main_connected_component, main_synchronous_component,
                       not_connected_to_same_bus_at_both_sides) -> Vector{String}

  Return the ids of the elements of a given `type` (a `LibPowsybl.ElementType`), with
  optional filtering by nominal voltage, country and connected/synchronous component.

  `nominal_voltages` accepts a single number or any collection of numbers (e.g. `400`,
  `[225, 400]`, `Set([400.0])`); `countries` accepts a single string or any collection
  of strings (e.g. `"FR"`, `["FR", "BE"]`). An empty collection means no filtering.

  By default only elements in the main connected and main synchronous components are
  returned; set `main_connected_component = false` / `main_synchronous_component = false`
  to include the others.
  """
  function get_elements_ids(network::NetworkHandle, type::LibPowsybl.ElementType;
                            nominal_voltages = Float64[],
                            countries = String[],
                            main_connected_component::Bool = true,
                            main_synchronous_component::Bool = true,
                            not_connected_to_same_bus_at_both_sides::Bool = false)
    voltages = Float64[Float64(v) for v in _as_collection(nominal_voltages)]
    country_codes = String[String(c) for c in _as_collection(countries)]
    ids = LibPowsybl.get_network_elements_ids(network.handle, type,
                                              StdVector{Float64}(voltages),
                                              StdVector{StdString}(country_codes),
                                              main_connected_component,
                                              main_synchronous_component,
                                              not_connected_to_same_bus_at_both_sides)
    return [String(element_id) for element_id in ids]
  end

  # ---------------------------------------------------------------------------
  # Node/breaker and bus/breaker topology views
  # ---------------------------------------------------------------------------

  """
      get_node_breaker_view_nodes(network::NetworkHandle, voltage_level_id::String) -> DataFrame

  Return the nodes of the node/breaker topology view of a voltage level.
  """
  function get_node_breaker_view_nodes(network::NetworkHandle, voltage_level_id::String)
    series_array = LibPowsybl.get_node_breaker_view_nodes(network.handle, voltage_level_id)
    return create_dataframe_from_series_array(series_array)
  end

  """
      get_node_breaker_view_switches(network::NetworkHandle, voltage_level_id::String) -> DataFrame

  Return the switches of the node/breaker topology view of a voltage level.
  """
  function get_node_breaker_view_switches(network::NetworkHandle, voltage_level_id::String)
    series_array = LibPowsybl.get_node_breaker_view_switches(network.handle, voltage_level_id)
    return create_dataframe_from_series_array(series_array)
  end

  """
      get_node_breaker_view_internal_connections(network::NetworkHandle, voltage_level_id::String) -> DataFrame

  Return the internal connections of the node/breaker topology view of a voltage level.
  """
  function get_node_breaker_view_internal_connections(network::NetworkHandle, voltage_level_id::String)
    series_array = LibPowsybl.get_node_breaker_view_internal_connections(network.handle, voltage_level_id)
    return create_dataframe_from_series_array(series_array)
  end

  """
      get_bus_breaker_view_buses(network::NetworkHandle, voltage_level_id::String) -> DataFrame

  Return the buses of the bus/breaker topology view of a voltage level.
  """
  function get_bus_breaker_view_buses(network::NetworkHandle, voltage_level_id::String)
    series_array = LibPowsybl.get_bus_breaker_view_buses(network.handle, voltage_level_id)
    return create_dataframe_from_series_array(series_array)
  end

  """
      get_bus_breaker_view_switches(network::NetworkHandle, voltage_level_id::String) -> DataFrame

  Return the switches of the bus/breaker topology view of a voltage level.
  """
  function get_bus_breaker_view_switches(network::NetworkHandle, voltage_level_id::String)
    series_array = LibPowsybl.get_bus_breaker_view_switches(network.handle, voltage_level_id)
    return create_dataframe_from_series_array(series_array)
  end

  """
      get_bus_breaker_view_elements(network::NetworkHandle, voltage_level_id::String) -> DataFrame

  Return the elements connected in the bus/breaker topology view of a voltage level.
  """
  function get_bus_breaker_view_elements(network::NetworkHandle, voltage_level_id::String)
    series_array = LibPowsybl.get_bus_breaker_view_elements(network.handle, voltage_level_id)
    return create_dataframe_from_series_array(series_array)
  end

  """
      create_elements(network, element_type, column_sets::AbstractVector)

  Create elements that need several dataframes (shunt compensators with their
  linear/non-linear sections, tap changers with their steps). `column_sets` holds one
  column set (a NamedTuple, `Dict`, or the pairs of a keyword list) per dataframe, in the
  order given by the creation schema. Trailing dataframes may be omitted and any dataframe
  may be left empty (`(;)`).
  """
  function create_elements(network::NetworkHandle, element_type::LibPowsybl.ElementType, column_sets::AbstractVector)
    c_dfs = _create_c_dataframes(LibPowsybl.get_network_elements_creation_dataframes_metadata(element_type),
                                 column_sets)
    LibPowsybl.create_element(network.handle, c_dfs, element_type)
    return nothing
  end

  """
      create_shunt_compensators(network; linear = nothing, non_linear = nothing, kwargs...)

  Create shunt compensators. The keyword arguments describe the shunt compensators
  themselves; the sections are given either as a `linear` model
  (`g_per_section`, `b_per_section`, `max_section_count`) or as a `non_linear` set of
  sections (`g`, `b`, one row per section). Both `linear` and `non_linear` are column
  sets (NamedTuples) whose `id` links back to the shunt.
  """
  function create_shunt_compensators(network::NetworkHandle; linear = nothing, non_linear = nothing, kwargs...)
    return create_elements(network, LibPowsybl.SHUNT_COMPENSATOR,
                           Any[kwargs,
                               linear === nothing ? (;) : linear,
                               non_linear === nothing ? (;) : non_linear])
  end

  function create_shunt_compensators(network::NetworkHandle, df::DataFrame; linear = nothing, non_linear = nothing)
    return create_elements(network, LibPowsybl.SHUNT_COMPENSATOR,
                           Any[df,
                               linear === nothing ? (;) : linear,
                               non_linear === nothing ? (;) : non_linear])
  end

  """
      create_ratio_tap_changers(network; steps, kwargs...)

  Create ratio tap changers. The keyword arguments describe the tap changers (their `id`
  is the transformer they are added to); `steps` is a column set with one row per step
  (`r`, `x`, `g`, `b`, `rho`).
  """
  function create_ratio_tap_changers(network::NetworkHandle; steps, kwargs...)
    return create_elements(network, LibPowsybl.RATIO_TAP_CHANGER, Any[kwargs, steps])
  end

  function create_ratio_tap_changers(network::NetworkHandle, df::DataFrame; steps)
    return create_elements(network, LibPowsybl.RATIO_TAP_CHANGER, Any[df, steps])
  end

  """
      create_phase_tap_changers(network; steps, kwargs...)

  Create phase tap changers. Like [`create_ratio_tap_changers`](@ref), but the `steps`
  additionally carry an `alpha` (phase shift) column.
  """
  function create_phase_tap_changers(network::NetworkHandle; steps, kwargs...)
    return create_elements(network, LibPowsybl.PHASE_TAP_CHANGER, Any[kwargs, steps])
  end

  function create_phase_tap_changers(network::NetworkHandle, df::DataFrame; steps)
    return create_elements(network, LibPowsybl.PHASE_TAP_CHANGER, Any[df, steps])
  end

  """
      create_boundary_lines(network; generation = nothing, kwargs...)

  Create boundary lines. The keyword arguments describe the boundary lines themselves;
  `generation` is an optional column set describing their generation part
  (`min_p`, `max_p`, `target_p`, `target_q`, `target_v`, `voltage_regulator_on`), whose
  `id` links back to the boundary line.
  """
  function create_boundary_lines(network::NetworkHandle; generation = nothing, kwargs...)
    return create_elements(network, LibPowsybl.BOUNDARY_LINE,
                           Any[kwargs, generation === nothing ? (;) : generation])
  end

  function create_boundary_lines(network::NetworkHandle, df::DataFrame; generation = nothing)
    return create_elements(network, LibPowsybl.BOUNDARY_LINE,
                           Any[df, generation === nothing ? (;) : generation])
  end

  # Convenience creators and updaters, one per single-dataframe element type.
  # Each entry generates both a keyword method and a DataFrame method.
  const _CREATORS = [
    ("substations", :SUBSTATION),
    ("voltage_levels", :VOLTAGE_LEVEL),
    ("buses", :BUS),
    ("busbar_sections", :BUSBAR_SECTION),
    ("loads", :LOAD),
    ("generators", :GENERATOR),
    ("batteries", :BATTERY),
    ("lines", :LINE),
    ("2_windings_transformers", :TWO_WINDINGS_TRANSFORMER),
    ("3_windings_transformers", :THREE_WINDINGS_TRANSFORMER),
    ("switches", :SWITCH),
    ("static_var_compensators", :STATIC_VAR_COMPENSATOR),
    ("lcc_converter_stations", :LCC_CONVERTER_STATION),
    ("vsc_converter_stations", :VSC_CONVERTER_STATION),
    ("hvdc_lines", :HVDC_LINE),
    ("tie_lines", :TIE_LINE),
    ("operational_limits", :OPERATIONAL_LIMITS),
    ("minmax_reactive_limits", :MINMAX_REACTIVE_LIMITS),
    ("curve_reactive_limits", :REACTIVE_CAPABILITY_CURVE_POINT),
    ("grounds", :GROUND),
    ("areas", :AREA),
    ("areas_voltage_levels", :AREA_VOLTAGE_LEVELS),
    ("areas_boundaries", :AREA_BOUNDARIES),
    ("internal_connections", :INTERNAL_CONNECTION),
    ("dc_lines", :DC_LINE),
    ("dc_nodes", :DC_NODE),
    ("dc_grounds", :DC_GROUND),
    ("voltage_source_converters", :VOLTAGE_SOURCE_CONVERTER),
  ]

  const _UPDATERS = [
    ("substations", :SUBSTATION),
    ("voltage_levels", :VOLTAGE_LEVEL),
    ("buses", :BUS),
    ("busbar_sections", :BUSBAR_SECTION),
    ("loads", :LOAD),
    ("generators", :GENERATOR),
    ("batteries", :BATTERY),
    ("boundary_lines", :BOUNDARY_LINE),
    ("boundary_lines_generation", :BOUNDARY_LINE_GENERATION),
    ("lines", :LINE),
    ("2_windings_transformers", :TWO_WINDINGS_TRANSFORMER),
    ("3_windings_transformers", :THREE_WINDINGS_TRANSFORMER),
    ("switches", :SWITCH),
    ("shunt_compensators", :SHUNT_COMPENSATOR),
    ("linear_shunt_compensator_sections", :LINEAR_SHUNT_COMPENSATOR_SECTION),
    ("non_linear_shunt_compensator_sections", :NON_LINEAR_SHUNT_COMPENSATOR_SECTION),
    ("static_var_compensators", :STATIC_VAR_COMPENSATOR),
    ("vsc_converter_stations", :VSC_CONVERTER_STATION),
    ("lcc_converter_stations", :LCC_CONVERTER_STATION),
    ("hvdc_lines", :HVDC_LINE),
    ("tie_lines", :TIE_LINE),
    ("ratio_tap_changers", :RATIO_TAP_CHANGER),
    ("ratio_tap_changer_steps", :RATIO_TAP_CHANGER_STEP),
    ("phase_tap_changers", :PHASE_TAP_CHANGER),
    ("phase_tap_changer_steps", :PHASE_TAP_CHANGER_STEP),
    ("operational_limits", :OPERATIONAL_LIMITS),
    ("terminals", :TERMINAL),
    ("branches", :BRANCH),
    ("injections", :INJECTION),
    ("grounds", :GROUND),
    ("areas", :AREA),
    ("dc_lines", :DC_LINE),
    ("dc_nodes", :DC_NODE),
    ("dc_buses", :DC_BUS),
    ("dc_grounds", :DC_GROUND),
    ("voltage_source_converters", :VOLTAGE_SOURCE_CONVERTER),
  ]

  for (suffix, element_type) in _CREATORS
    name = Symbol("create_", suffix)
    @eval begin
      $name(network::NetworkHandle; kwargs...) = create_elements(network, LibPowsybl.$element_type; kwargs...)
      $name(network::NetworkHandle, df::DataFrame; kwargs...) = create_elements(network, LibPowsybl.$element_type, df; kwargs...)
    end
  end

  for (suffix, element_type) in _UPDATERS
    name = Symbol("update_", suffix)
    @eval begin
      $name(network::NetworkHandle; kwargs...) = update_elements(network, LibPowsybl.$element_type; kwargs...)
      $name(network::NetworkHandle, df::DataFrame; kwargs...) = update_elements(network, LibPowsybl.$element_type, df; kwargs...)
    end
  end

  add_aliases(network::NetworkHandle; kwargs...) = create_elements(network, LibPowsybl.ALIAS; kwargs...)
  add_aliases(network::NetworkHandle, df::DataFrame; kwargs...) = create_elements(network, LibPowsybl.ALIAS, df; kwargs...)

  # Extension creation, update and removal
  """
      get_extensions_information() -> DataFrame

  Return a DataFrame describing all the extensions supported by the underlying PowSyBl
  installation (name, attributes, ...).
  """
  function get_extensions_information()
    series_array = LibPowsybl.get_extensions_information()
    return create_dataframe_from_series_array(series_array)
  end

  """
      create_extensions(network, extension_name; kwargs...)

  Create extensions of type `extension_name` (e.g. `"activePowerControl"`). Each keyword
  argument is a column of the extension's creation dataframe; the index column is usually
  `id` (the element the extension is attached to). See [`get_extensions_names`](@ref) for
  the available extension types.
  """
  function create_extensions(network::NetworkHandle, extension_name::String; kwargs...)
    # Goes through the multi-dataframe path so that an extension whose schema declares
    # several dataframes still gets them all, the trailing ones empty.
    return create_extensions(network, extension_name, Any[kwargs])
  end

  """
      create_extensions(network, extension_name, column_sets::AbstractVector)

  Create extensions that need several dataframes. `column_sets` holds one column set (a
  NamedTuple, `Dict`, or the pairs of a keyword list) per dataframe, in the order given by
  the extension's creation schema. Trailing dataframes may be omitted and any dataframe may
  be left empty (`(;)`). A `DataFrame` may be used for any of the column
  sets, and a lone `DataFrame` may be passed instead of the vector.
  """
  function create_extensions(network::NetworkHandle, extension_name::String, column_sets::AbstractVector)
    c_dfs = _create_c_dataframes(LibPowsybl.get_network_extensions_creation_dataframes_metadata(extension_name),
                                 column_sets)
    LibPowsybl.create_extensions(network.handle, c_dfs, extension_name)
    return nothing
  end

  function create_extensions(network::NetworkHandle, extension_name::String, df::DataFrame; kwargs...)
    _reject_mixed_input(kwargs)
    return create_extensions(network, extension_name, Any[df])
  end

  """
      update_extensions(network, extension_name, df::DataFrame; table_name = "")

  Update existing extensions from a `DataFrame` instead of named arguments.
  """
  function update_extensions(network::NetworkHandle, extension_name::String, df::DataFrame;
                             table_name::String = "", kwargs...)
    _reject_mixed_input(kwargs)
    return update_extensions(network, extension_name; table_name = table_name, _column_pairs(df)...)
  end

  """
      update_extensions(network, extension_name; table_name = "", kwargs...)

  Update existing extensions of type `extension_name`. Some extensions expose several
  tables (e.g. a main table and a secondary one); `table_name` selects which one to
  update (empty for the default table).
  """
  function update_extensions(network::NetworkHandle, extension_name::String; table_name::String = "", kwargs...)
    c_df = _create_c_dataframe(kwargs, LibPowsybl.get_network_extensions_dataframe_metadata(extension_name, table_name))
    LibPowsybl.update_extensions(network.handle, extension_name, table_name, c_df)
    return nothing
  end

  """
      remove_extensions(network, extension_name, ids)
      remove_extensions(network, extension_name, id)

  Remove the extensions of type `extension_name` from the elements with the given ids.
  """
  function remove_extensions(network::NetworkHandle, extension_name::String, ids::Vector{String})
    LibPowsybl.remove_extensions(network.handle, extension_name, StdVector{StdString}(ids))
    return nothing
  end

  function remove_extensions(network::NetworkHandle, extension_name::String, id::String)
    return remove_extensions(network, extension_name, [id])
  end

  # In-memory and probing I/O
  # ---------------------------------------------------------------------------

  """
      load_from_string(file_name, file_content[, parameters[, post_processors]]) -> NetworkHandle

  Load a network from an in-memory string. `file_name` is only used for its extension,
  which selects the format (e.g. `"network.xiidm"`, `"case.uct"`); `file_content` is the
  actual data.
  """
  function load_from_string(file_name::String, file_content::String,
                            parameters::Dict{String, String} = Dict{String, String}(),
                            post_processors::Vector{String} = Vector{String}())::NetworkHandle
      handle = LibPowsybl.load_from_string(file_name, file_content,
                                           LibPowsybl.dict_to_string_string_map(parameters),
                                           StdVector{StdString}(post_processors))
    return NetworkHandle(handle,
        LibPowsybl.id(handle),
        LibPowsybl.name(handle),
        LibPowsybl.source_format(handle),
        LibPowsybl.forecast_distance(handle),
        LibPowsybl.case_date(handle))
  end

  """
      save_to_string(network[, format[, parameters]]) -> String

  Export a network to a string in the given `format`, instead of to a file.
  """
  function save_to_string(network::NetworkHandle, format::String = "XIIDM",
                          parameters::Dict{String, String} = Dict{String, String}())::String
      return String(LibPowsybl.save_to_string(network.handle, format, LibPowsybl.dict_to_string_string_map(parameters)))
  end

  """
      update_from_file(network, network_file[, parameters[, post_processors]])

  Update an existing network in place with the data read from `network_file` (for
  instance to refresh state variables from a solved case).
  """
  function update_from_file(network::NetworkHandle, network_file::String,
                          parameters::Dict{String, String} = Dict{String, String}(),
                          post_processors::Vector{String} = Vector{String}())
      LibPowsybl.update_network(network.handle, network_file,
                                LibPowsybl.dict_to_string_string_map(parameters),
                                StdVector{StdString}(post_processors))
      return nothing
  end

  """
      is_loadable(network_file) -> Bool

  Return `true` if `network_file` can be imported as a network (its format is recognised).
  """
  function is_loadable(network_file::String)
      return LibPowsybl.is_network_loadable(network_file)
  end

  include("NetworkCreationUtils.jl")
end
