"""
    traverse_dict(dict::AbstractDict; path=[])

Traverse a dictionary and return all paths from the root to the leaf nodes.

# Arguments
- `dict::AbstractDict` is a dictionary that needs to be traversed.

# Conditional arguments
- `path` is an array representing the current path from the root to the current node. The
  `path` is mainly used for recursive calls and typically does not need to be provided when
  calling the function.

# Returns
- An array of arrays, where each sub-array represents a path from the root to a leaf node in
  the dictionary. The last element of each sub-array is the value of the leaf node, and the
  rest of the elements represent the keys leading to that value in the dictionary.

# Example
```julia
dict = Dict("key1" => Dict("subkey1" => "value1", "subkey2" => "value2"), "key2" => "value3")
traverse_dict(dict)  # returns [["key1", "subkey1", "value1"], ["key1", "subkey2", "value2"], ["key2", "value3"]]
```
"""
function traverse_dict(dict::AbstractDict, path=[])
    result = []
    for (key, value) ∈ dict
        newpath = deepcopy(path)
        push!(newpath, key)
        if isa(value, AbstractDict)
            result = vcat(result, traverse_dict(value, newpath))
        else
            push!(result, push!(newpath, value))
        end
    end
    return result
end

"""
    update_dict(dict::AbstractDict, paths::Array)

Update the values in a dictionary based on the provided paths. A path that is not present in
the dictionary results in a warning.

# Arguments
- `dict::AbstractDict` is a dictionary that needs to be updated.
- `paths::Array` is an array of arrays, where each sub-array represents a path in the
  dictionary. The last element of each sub-array is the new value to be set, and the rest of
  the elements represent the keys leading to that value in the dictionary.

# Returns
- The updated dictionary.

# Example
```julia
dict = Dict("key1" => Dict("subkey1" => "value1", "subkey2" => "value2"), "key2" => "value3")
paths = [["key1", "subkey1", "new_value1"], ["key2", "new_value2"]]
update_dict(dict, paths)  # returns Dict("key1" => Dict("subkey1" => "new_value1", "subkey2" => "value2"), "key2" => "new_value2")
```
"""
function update_dict(dict::AbstractDict, paths::Array)
    for path ∈ paths
        sub_dict = dict
        for key ∈ path[1:(end-2)]
            sub_dict = isa(sub_dict, AbstractDict) ? get(sub_dict, key, nothing) : nothing
        end
        last_key = path[end-1]
        if isa(sub_dict, AbstractDict) && haskey(sub_dict, last_key)
            sub_dict[last_key] = path[end]
        else
            @warn(
                "The key `$(join(path[1:(end-1)], "."))` of the storyline is not present " *
                "in the file in `Default`. Its value is hence ignored.",
            )
        end
    end
    return dict
end

"""
    re_add_tags!(file_out::String, merged::AbstractDict, tags::Dict)
    re_add_tags!(file_out::String, merged::AbstractDict, tags::Dict, tags_star::Dict)

Add missing tags to a merged YAML file and write the updated file. The tags are added to
the keys with the same name and indentation, and an `ArgumentError` is thrown if a key is
not present in the merged file.

# Arguments
- `file_out` is a string representing the path of the output file where the updated YAML file
  will be written.
- `merged` is a dictionary representing the merged YAML file.
- `tags` is a dictionary where each key-value pair represents a `&`-tag
  (*e.g.*, "Test1"=> " &default_Test1"). These tags will be added to the corresponding keys
  in the merged file.
- `tags_star` is a dictionary where each key-value pair represents a `<<: *`-tag,
  (*e.g.*, ["Region1","Test1","<<: *default_Test1"] => "<<: *default_Test1"). These tags will
  be added to the corresponding keys in the merged file, but only if the key ends with a `*`.
"""
function re_add_tags!(file_out::String, merged::AbstractDict, tags::Dict)
    # write the merged file to yaml and read it as txt
    YAML.write_file(file_out, merged)
    merged_txt = open(file_out) do f
        readlines(f)
    end

    #find the techs defined as defaults and add the missing tags
    for (k, v) ∈ tags
        i = findfirst(x -> x == "$(k):", merged_txt)
        isnothing(i) && throw(
            ArgumentError(
                "The key `$(strip(k))` with the anchor `$(strip(v))` is not present in " *
                "the merged file `$(file_out)`.",
            ),
        )
        merged_txt[i] = merged_txt[i] * v
    end

    #write the updated file with the tags
    open(file_out, "w") do file
        write(file, join(merged_txt, "\n"))
    end
end
function re_add_tags!(file_out::String, merged::AbstractDict, tags::Dict, tags_star::Dict)
    # write the merged file to yaml and read it as txt
    YAML.write_file(file_out, merged)
    merged_txt = open(file_out) do f
        readlines(f)
    end

    # identify the defaults and add the missing tags
    for (k, v) ∈ tags
        i = findfirst(x -> x == "$(k):", merged_txt)
        isnothing(i) && throw(
            ArgumentError(
                "The key `$(strip(k))` with the anchor `$(strip(v))` is not present in " *
                "the merged file `$(file_out)`.",
            ),
        )
        merged_txt[i] = merged_txt[i] * v
    end

    merged_txt = replace.(merged_txt, r" ~$" => "")
    for (k, v) ∈ tags_star
        # the last element of k is the tag to be added
        i = findfirst(x -> k[1:(end-1)] == get_path(merged_txt, x), eachindex(merged_txt))
        isnothing(i) && throw(
            ArgumentError(
                "The key `$(join(k[1:(end-1)], "."))` with the merge key `$(strip(v))` " *
                "is not present in the merged file `$(file_out)`.",
            ),
        )
        # finds " ~" at ends of string
        if i != length(merged_txt)
            insert!(merged_txt, i + 1, v)
        else
            push!(merged_txt, v)
        end
    end

    # write the updated file with the tags
    open(file_out, "w") do file
        write(file, join(merged_txt, "\n"))
    end
end

"""
    get_path(lines, line_number::Int)

Return the path of a node in a tree represented as indented lines.

# Arguments
- `lines` is an array of strings where each string represents a node in the tree. The
  indentation (number of leading spaces) in each line represents the depth of the node in
  the tree. The node is given by the key of the line, while empty lines and comment lines
  are skipped.
- `line_number::Int` is an integer representing the line number (1-indexed) of the node for
  which the path is to be returned.

# Returns
- An array of strings representing the path from the root to the specified node. Each string
  in the array is a node in the path, in order from the root to the specified node.

# Example
```julia
lines = ["root", "  child1", "    grandchild1", "  child2"]
get_path(lines, 3)  # returns ["root", "child1", "grandchild1"]
```
"""
function get_path(lines, line_number::Int)
    path = []
    for (i, line) ∈ enumerate(lines)
        # Only the key of a line is used, while empty and comment lines are skipped
        node = strip(first(split(line, ":")))
        (isempty(node) || startswith(node, "#")) && continue
        indent = (length(line) - length(lstrip(line))) ÷ 2
        if indent >= length(path)
            push!(path, node)
        else
            path = path[1:indent]
            push!(path, node)
        end
        if i == line_number
            return path
        end
    end
end
