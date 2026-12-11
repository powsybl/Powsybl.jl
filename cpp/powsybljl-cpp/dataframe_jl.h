#ifndef DATAFRAME_JL_H
#define DATAFRAME_JL_H

#include <memory>
#include <string>
#include <vector>

#include "jlcxx/jlcxx.hpp"
#include "powsybl-cpp.h"

// Julia counterpart of pypowsybl's createDataframe (bindings.cpp): builds a C `dataframe`
// in a single call from parallel arrays. `columnsValues` is a Julia Vector{Any} whose
// i-th entry is a Vector{String}, Vector{Float64} or Vector{Int32}, matching
// columnsTypes[i] (0 = string, 1 = double, 2 = int, 3 = bool as 0/1 ints).
// The data is copied into C-owned buffers, freed by the shared_ptr deleter.
std::shared_ptr<dataframe> createDataframe(jlcxx::ArrayRef<jl_value_t*> columnsValues,
                                           const std::vector<std::string>& columnsNames,
                                           const std::vector<int>& columnsTypes,
                                           const std::vector<int>& isIndex);

// Wraps several dataframes into the `dataframe_array` expected by element/extension
// creation. The array only references the dataframes: they must outlive it.
std::shared_ptr<dataframe_array> createDataframeArray(const std::vector<std::shared_ptr<dataframe>>& dataframes);

#endif
