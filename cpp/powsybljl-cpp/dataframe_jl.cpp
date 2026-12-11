#include "dataframe_jl.h"

#include <cstring>
#include <stdexcept>

namespace {

void deleteDataframe(dataframe* df) {
    for (int i = 0; i < df->series_count; i++) {
        series* column = df->series + i;
        if (column->type == 0) {
            pypowsybl::deleteCharPtrPtr((char**) column->data.ptr, column->data.length);
        } else if (column->type == 1) {
            delete[] (double*) column->data.ptr;
        } else if (column->type == 2 || column->type == 3) {
            delete[] (int*) column->data.ptr;
        }
        delete[] column->name;
    }
    delete[] df->series;
    delete df;
}

char* copyName(const std::string& name) {
    char* copy = new char[name.size() + 1];
    std::memcpy(copy, name.c_str(), name.size() + 1);
    return copy;
}

bool isVectorOf(jl_value_t* value, jl_datatype_t* elementType) {
    return jl_typeof(value) == jl_apply_array_type((jl_value_t*) elementType, 1);
}

[[noreturn]] void wrongType(const std::string& name, const char* expected) {
    throw std::runtime_error("Data of column \"" + name + "\" has the wrong type, expected " + expected);
}

} // namespace

std::shared_ptr<dataframe> createDataframe(jlcxx::ArrayRef<jl_value_t*> columnsValues,
                                           const std::vector<std::string>& columnsNames,
                                           const std::vector<int>& columnsTypes,
                                           const std::vector<int>& isIndex) {
    const int count = (int) columnsNames.size();
    if ((int) columnsValues.size() != count || (int) columnsTypes.size() != count || (int) isIndex.size() != count) {
        throw std::runtime_error("createDataframe: values, names, types and index flags must have the same length");
    }

    std::shared_ptr<dataframe> df(new dataframe(), deleteDataframe);
    df->series = new series[count]();
    // Grown column by column, so the deleter only frees what has been allocated if a
    // later column throws.
    df->series_count = 0;

    for (int i = 0; i < count; i++) {
        const std::string& name = columnsNames[i];
        const int type = columnsTypes[i];
        jl_value_t* value = columnsValues[i];
        series* column = df->series + i;
        column->index = isIndex[i] ? 1 : 0;
        column->type = type;
        column->mask = nullptr;

        if (type == 0) {
            if (!isVectorOf(value, jl_string_type)) wrongType(name, "Vector{String}");
            jlcxx::ArrayRef<jl_value_t*> values((jl_array_t*) value);
            std::vector<std::string> strings;
            strings.reserve(values.size());
            for (jl_value_t* s : values) strings.emplace_back(jl_string_ptr(s), jl_string_len(s));
            column->data.ptr = pypowsybl::copyVectorStringToCharPtrPtr(strings);
            column->data.length = (int) strings.size();
        } else if (type == 1) {
            if (!isVectorOf(value, jl_float64_type)) wrongType(name, "Vector{Float64}");
            jlcxx::ArrayRef<double> values((jl_array_t*) value);
            double* data = new double[values.size()];
            std::copy(values.begin(), values.end(), data);
            column->data.ptr = data;
            column->data.length = (int) values.size();
        } else if (type == 2 || type == 3) {
            if (!isVectorOf(value, jl_int32_type)) wrongType(name, "Vector{Int32}");
            jlcxx::ArrayRef<int32_t> values((jl_array_t*) value);
            int* data = new int[values.size()];
            std::copy(values.begin(), values.end(), data);
            column->data.ptr = data;
            column->data.length = (int) values.size();
        } else {
            throw std::runtime_error("Column \"" + name + "\" has an unsupported series type " + std::to_string(type));
        }
        column->name = copyName(name);
        df->series_count = i + 1;
    }
    return df;
}

std::shared_ptr<dataframe_array> createDataframeArray(const std::vector<std::shared_ptr<dataframe>>& dataframes) {
    std::shared_ptr<dataframe_array> array(new dataframe_array(), [] (dataframe_array* a) {
        delete[] a->dataframes;
        delete a;
    });
    array->dataframes = new dataframe[dataframes.size()];
    for (size_t i = 0; i < dataframes.size(); i++) {
        array->dataframes[i] = *dataframes[i];   // shallow copy: series still owned by dataframes[i]
    }
    array->dataframes_count = (int) dataframes.size();
    return array;
}
