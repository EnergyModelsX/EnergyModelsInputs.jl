"""
    merge_case(folder::String, filename::String, casetype::AbstractInputCase, storyline::AbstractStoryline)

Merges the different YAML files into a single large file to allow for the application of the
merge key (default) concept of the YAML language. The single file has the suffix `_merged`.

The default approach for an [`AbstractInputCase`](@ref) utilizes the order specified in
[`merge_names`](@ref).

# Arguments
- `folder::String` is the directory where the YAML files are located.
- `casetype::AbstractInputCase` is the specified input case file.
- `storyline` is the storyline object.
"""
function merge_case(
    folder::String,
    casetype::AbstractInputCase,
    storyline::AbstractStoryline,
)
    filename = name(casetype)
    open(joinpath(folder, filename * "_merged.yml"), "w") do file
        for name ∈ merge_names(casetype)
            write(file, read(joinpath(folder, name * ".yml"), String))
            write(file, "\n")
        end
    end
    # Load the merged file using YAML, this removes duplicate, keeping the data coming last
    disable_logging(Error)
    merged_data = YAML.load_file(joinpath(folder, filename * "_merged.yml"))
    disable_logging(Debug)

    # Save this cleaned data as a yml file
    YAML.write_file(joinpath(folder, filename * "_merged.yml"), merged_data)
end


"""
    merge_inputs_storyline(sheets, folder, merge_dir, casename, storyline, casetype)

Merge input files from a default directory and a storyline-specific directory into a new directory.

# Arguments
- `sheets`: A collection of sheet names to be processed.
- `folder` is the root directory containing the default and storyline-specific directories.
- `merge_dir` is the location of the merged data
- `casename` is the name of the case file.
- `storyline` is the storyline object.
- `casetype` is the type of the case object.
"""
function merge_inputs_storyline(sheets, folder, merge_dir, casename, storyline, casetype)
    disable_logging(Error)
    config = YAML.load_file(joinpath(folder, "Default", "storyline_config.yml"))
    disable_logging(Debug)

    for sheet ∈ sheets
        filename = "$((sheet=="case" ? casename : sheet)).yml"
        key = occursin("case", sheet) ? "case" : sheet
        if config[key] == "deep"
            if isfile(joinpath(folder, name(storyline), filename))
                merge_yaml_deep(
                    joinpath(folder, "Default", filename),
                    joinpath(folder, name(storyline), filename),
                    joinpath(merge_dir, filename),
                )
            else
                cp(
                    joinpath(folder, "Default", filename),
                    joinpath(merge_dir, filename);
                    force = true,
                )
            end
        elseif config[key] == "normal"
            if isfile(joinpath(folder, name(storyline), filename))
                merge_yaml(
                    joinpath(folder, "Default", filename),
                    joinpath(folder, name(storyline), filename),
                    joinpath(merge_dir, filename),
                )
            else
                cp(
                    joinpath(folder, "Default", filename),
                    joinpath(merge_dir, filename);
                    force = true,
                )
            end
        end
    end
end

"""
    merge_yaml(file_def::String, file_spe::String, file_out::String)

Merge two YAML files into a single output file at the first level.

This function merges two YAML files into a single output file. It first loads the contents
of the input files as dictionaries. Then it merges each level 1 element from the specific
file into the default file. If an element exists in the specific file but not in the default
file, it adds that element to the merged dictionary.

After merging, it reads the default file as text and finds the default tags (lines
containing "&") in the default file. It stores these tags in a dictionary.

Finally, it re-adds the tags to the merged dictionary and saves the result to the output file.

# Arguments
- `file_def::String` is the path to the default YAML file.
- `file_spe::String` is the path to the specific YAML file.
- `file_out::String` is the path to the output file where the result will be written.

# Description
# Examples
```julia
merge_yaml("default.yaml", "specific.yaml", "output.yaml")
```
"""
function merge_yaml(file_def::String, file_spe::String, file_out::String)
    # load files
    default_dat = YAML.load(open(file_def))
    spe_dat = YAML.load(open(file_spe))

    # merge each level1 element
    merged = Dict()
    for x ∈ keys(default_dat)
        if x ∈ keys(spe_dat)
            merged[x] = merge(default_dat[x], spe_dat[x])
        else
            merged[x] = default_dat[x]
        end
    end

    # read the default file as txt
    default_txt = open(file_def) do f
        readlines(f)
    end

    # find the default tags in the default file
    default_tags = filter(x -> occursin("&", x), default_txt)
    tags = Dict()
    for l ∈ default_tags
        tmp = split(l, ":")
        tags[tmp[1]] = tmp[2]
    end

    # readd the tags and save the file
    re_add_tags(merged, tags, file_out)
    return
end

"""
    merge_yaml_deep(file_def::String, file_spe::String, file_out::String)

Merge two YAML files into a single output file.

This function merges two YAML files into a single output file. It first reads the contents
of the input files as text. Then it retrieves the "&" tags and the "<<: *" tags from the
default file and stores them in dictionaries. After removing these tags from the input files,
it parses the remaining text as nested dictionaries. It then finds the elements from the
specific file ∈ the default file and updates the values. Finally, it re-adds the tags to the
    merged dictionary and saves the result to the output file.

# Arguments
- `file_def::String` is the path to the default YAML file.
- `file_spe::String` is the path to the specific YAML file.
- `file_out::String` is the path to the output file where the result will be written.

# Examples
```julia
merge_yaml_deep("default.yaml", "specific.yaml", "output.yaml")
```
"""
function merge_yaml_deep(file_def::String, file_spe::String, file_out::String)
    # read the input file as txt
    def_txt = open(file_def) do f
        readlines(f)
    end
    spe_txt = open(file_spe) do f
        readlines(f)
    end
    def_txt = [x for x ∈ def_txt if x != ""]
    # retrieve the "&" tags
    default_tags = filter(x -> occursin("&", x), def_txt)
    tags = Dict()
    for l ∈ default_tags
        tmp = split(l, ":")
        tags[tmp[1]] = tmp[2]
    end

    # retrieve the "<<: *" tags
    # the <<: tag must be right under the parent for this to work
    default_tags_star = filter(x -> occursin("<<:", x), def_txt)
    tags_star = Dict()
    for l ∈ unique(default_tags_star)
        i_s = findall(x -> x == l, def_txt)
        for i ∈ i_s
            tags_star[get_path(def_txt, i)] = def_txt[i]
        end
    end

    # remove the tags from the default and storyline file
    def_txt = filter(x -> !occursin("<<:", x), def_txt)
    spe_txt = filter(x -> !occursin("<<:", x), spe_txt)

    # parse them as nested dictionary
    def_dat = YAML.load(join(def_txt, "\n"))
    spe_dat = YAML.load(join(spe_txt, "\n"))

    # find the elements from spec_file in filedef and update the values
    to_change = traverse_dict(spe_dat)
    merged = update_dict(def_dat, to_change)

    # readd the tags and save the file
    re_add_tags(merged, tags, tags_star, file_out)
    return
end
