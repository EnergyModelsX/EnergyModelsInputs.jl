"""
    merge_yaml(file_def::String, file_spe::String, file_out::String)

Merge two YAML files into a single output file at the first level.

# Arguments
- `file_def::String`: The path to the default YAML file.
- `file_spe::String`: The path to the specific YAML file.
- `file_out::String`: The path to the output file where the result will be written.

# Description
This function merges two YAML files into a single output file. It first loads the contents
of the input files as dictionaries. Then it merges each level 1 element from the specific
file into the default file. If an element exists in the specific file but not in the default
file, it adds that element to the merged dictionary.

After merging, it reads the default file as text and finds the default tags (lines
containing "&") in the default file. It stores these tags in a dictionary.

Finally, it re-adds the tags to the merged dictionary and saves the result to the output file.

# Returns
- Nothing. The result is written to `file_out`.

# Examples
```julia
merge_yaml("default.yaml", "specific.yaml", "output.yaml")
```
"""
function merge_yaml(file_def, file_spe, file_out)
    # load files
    default_dat = YAML.load(open(file_def))
    spe_dat = YAML.load(open(file_spe))

    #merge each level1 element
    merged = Dict()
    for x ∈ keys(default_dat)
        if x ∈ keys(spe_dat)
            merged[x] = merge(default_dat[x], spe_dat[x])
        else
            merged[x] = default_dat[x]
        end
    end

    #read the default file as txt
    default_txt = open(file_def) do f
        readlines(f)
    end

    #find the default tags in the default file
    default_tags = filter(x -> occursin("&", x), default_txt)
    tags = Dict()
    for l ∈ default_tags
        tmp = split(l, ":")
        tags[tmp[1]] = tmp[2]
    end

    #readd the tags and save the file
    re_add_tags(merged, tags, file_out)
    return
end

"""
    merge_yaml_deep(file_def::String, file_spe::String, file_out::String)

Merge two YAML files into a single output file.

# Arguments
- `file_def::String`: The path to the default YAML file.
- `file_spe::String`: The path to the specific YAML file.
- `file_out::String`: The path to the output file where the result will be written.

# Description
This function merges two YAML files into a single output file. It first reads the contents
of the input files as text. Then it retrieves the "&" tags and the "<<: *" tags from the
default file and stores them in dictionaries. After removing these tags from the input files,
it parses the remaining text as nested dictionaries. It then finds the elements from the
specific file ∈ the default file and updates the values. Finally, it re-adds the tags to the
 merged dictionary and saves the result to the output file.

# Returns
Nothing. The result is written to `file_out`.

# Examples
```julia
merge_yaml_deep("default.yaml", "specific.yaml", "output.yaml")
```
"""
function merge_yaml_deep(file_def, file_spe, file_out)
    #read the input file as txt
    def_txt = open(file_def) do f
        readlines(f)
    end
    spe_txt = open(file_spe) do f
        readlines(f)
    end
    def_txt = [x for x ∈ def_txt if x != ""]
    #retrieve the "&" tags
    default_tags = filter(x -> occursin("&", x), def_txt)
    tags = Dict()
    for l ∈ default_tags
        tmp = split(l, ":")
        tags[tmp[1]] = tmp[2]
    end

    #retrieve the "<<: *" tags
    default_tags_star = filter(x -> occursin("<<:", x), def_txt)
    tags_star = Dict()
    for l ∈ unique(default_tags_star)
        i_s = findall(x -> x == l, def_txt)
        for i ∈ i_s
            tags_star[get_path(def_txt, i)] = def_txt[i] # the <<: tag must be right under the parent for this to work
        end
    end

    #remove the tags from the default and storyline file
    def_txt = filter(x -> !occursin("<<:", x), def_txt)
    spe_txt = filter(x -> !occursin("<<:", x), spe_txt)

    #parse them as nested dictionary
    def_dat = YAML.load(join(def_txt, "\n"))
    spe_dat = YAML.load(join(spe_txt, "\n"))

    #find the elements from spec_file in filedef and update the values
    to_change = traverse_dict(spe_dat)
    merged = update_dict(def_dat, to_change)

    #readd the tags and save the file
    re_add_tags(merged, tags, tags_star, file_out)
    return
end

"""
    traverse_dict(dict::Dict, path=[])

Traverse a dictionary and return all paths from the root to the leaf nodes.

# Arguments
- `dict`: A dictionary that needs to be traversed.
- `path`: An array representing the current path from the root to the current node. This is
  mainly used for recursive calls and typically does not need to be provided when calling
  the function.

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
function traverse_dict(dict::Dict, path = [])
    result = []
    for (key, value) ∈ dict
        new_path = copy(path)
        push!(new_path, key)
        if isa(value, Dict)
            result = vcat(result, traverse_dict(value, new_path))
        else
            push!(new_path, value)
            push!(result, new_path)
        end
    end
    return result
end

"""
    update_dict(dict::Dict, paths::Array)

Update the values in a dictionary based on the provided paths.

# Arguments
- `dict`: A dictionary that needs to be updated.
- `paths`: An array of arrays, where each sub-array represents a path in the dictionary. The
  last element of each sub-array is the new value to be set, and the rest of the elements
  represent the keys leading to that value in the dictionary.

# Returns
- The updated dictionary.

# Example
```julia
dict = Dict("key1" => Dict("subkey1" => "value1", "subkey2" => "value2"), "key2" => "value3")
paths = [["key1", "subkey1", "new_value1"], ["key2", "new_value2"]]
update_dict(dict, paths)  # returns Dict("key1" => Dict("subkey1" => "new_value1", "subkey2" => "value2"), "key2" => "new_value2")
```
"""
function update_dict(dict::Dict, paths::Array)
    for path ∈ paths
        sub_dict = dict
        for i ∈ 1:(length(path)-2)
            key = path[i]
            if haskey(sub_dict, key)
                sub_dict = sub_dict[key]
            else
                println("Key ", key, " not found in dictionary")
                break
            end
        end
        last_key = path[end-1]
        if haskey(sub_dict, last_key)
            sub_dict[last_key] = path[end]
        else
            println("Key ", last_key, " not found in dictionary")
        end
    end
    return dict
end

"""
    re_add_tags(merged, tags, tags_star, file_out)

Add missing tags to a merged YAML file and write the updated file.

# Arguments
- `merged`: A dictionary representing the merged YAML file.
- `tags`: A dictionary where each key-value pair represents a `&`-tag
  (*e.g.*, "Test1"=> " &default_Test1"). These tags will be added to the corresponding keys
  in the merged file.
- `tags_star`: A dictionary where each key-value pair represents a `<<: *`-tag,
  (*e.g.*, ["Region1","Test1","<<: *default_Test1"] => "<<: *default_Test1"). These tags will
  be added to the corresponding keys in the merged file, but only if the key ends with a `*`.
- `file_out`: A string representing the path of the output file where the updated YAML file
  will be written.

# Returns
- This function does not return a value. It writes the updated YAML file to `file_out`.
"""
function re_add_tags(merged, tags, file_out)
    #write the merged file to yaml and read it as txt
    YAML.write_file(file_out, merged)
    merged_txt = open(file_out) do f
        readlines(f)
    end

    #find the techs defined as defaults and add the missing tags
    for i ∈ eachindex(merged_txt)
        for (k, v) ∈ tags
            if occursin(k, merged_txt[i])
                merged_txt[i] = merged_txt[i] * v
            end
        end
    end

    #write the updated file with the tags
    open(file_out, "w") do file
        write(file, join(merged_txt, "\n"))
    end
    return
end

function re_add_tags(merged, tags, tags_star, file_out)
    #write the merged file to yaml and read it as txt
    YAML.write_file(file_out, merged)
    merged_txt = open(file_out) do f
        readlines(f)
    end

    #find the techs defined as defaults and add the missing tags

    for (k, v) ∈ tags
        i = findfirst(x -> x == "$(k):", merged_txt)
        merged_txt[i] = merged_txt[i] * v
    end

    merged_txt = replace.(merged_txt, r" ~$" => "")
    for (k, v) ∈ tags_star
        #i = findfirst(x->occursin(k,x), merged_txt)
        i = findfirst(x -> k[1:(end-1)] == get_path(merged_txt, x), eachindex(merged_txt)) # the last element of k is the tag to be added
        #finds " ~" at ends of string
        if i != length(merged_txt)
            insert!(merged_txt, i + 1, v)
        else
            push!(merged_txt, v)
        end
    end

    #write the updated file with the tags
    open(file_out, "w") do file
        write(file, join(merged_txt, "\n"))
    end
    return
end

"""
    get_path(lines, line_number::Int)

Return the path of a node in a tree represented as indented lines.

# Arguments
- `lines`: An array of strings where each string represents a node in the tree. The
  indentation (number of leading spaces) in each line represents the depth of the node in
  the tree.
- `line_number`: An integer representing the line number (1-indexed) of the node for which
  the path is to be returned.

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
        indent = count(c -> c == ' ', line) ÷ 2
        node = strip(line)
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
