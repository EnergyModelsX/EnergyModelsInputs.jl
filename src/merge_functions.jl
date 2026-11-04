"""
    merge_case(files::AbstractDict{String,String}, casetype::AbstractInputCase, storyline::AbstractStoryline)

Merges the texts of the different YAML files in `files` into a single text to allow for the
application of the merge key (default) concept of the YAML language and returns the loaded
merged data.

The default approach for an [`AbstractInputCase`](@ref) utilizes the order specified in
[`merge_names`](@ref).

## Arguments
- `files::AbstractDict{String,String}` is the dictionary of the texts of the YAML files with
  their paths relative to the base folder as keys, as created by [`cp_input!`](@ref).
- `casetype::AbstractInputCase` is the specified input case file.
- `storyline` is the storyline object.
"""
function merge_case(
    files::AbstractDict{String,String},
    casetype::AbstractInputCase,
    storyline::AbstractStoryline,
)
    case_name = name(casetype)

    # Concatenate the texts in a buffer instead of a merged file
    io = IOBuffer()

    # Add all the standard files where we do not have to worry about modifying the
    # entries when utilizing a directory
    for file_name ∈ merge_names(casetype)
        if haskey(files, file_name * ".yml")
            write(io, files[file_name*".yml"])
            write(io, "\n")
        else
            # Write the texts of all sub files of the directory into the buffer
            for (sub_file, txt) ∈ files
                startswith(sub_file, file_name * "/") || continue
                write(io, txt)
                write(io, "\r\n")
            end
        end
    end

    # Add the case file
    if haskey(files, case_name * ".yml")
        write(io, files[case_name*".yml"])
        write(io, "\n")
    else
        # Add the settings file, if present
        if haskey(files, case_name * "/settings.yml")
            write(io, files[case_name*"/settings.yml"])
            write(io, "\n")
        end

        # Identify all subfiles for `AbstractElement`s and iterate through them
        prefix = case_name * "/"
        case_files = chopprefix.(filter(startswith(prefix), collect(keys(files))), prefix)
        for element ∈ element_names(casetype)

            # Identify the files for a given type
            sub_files = filter(startswith(element), case_files)
            !isempty(sub_files) && write(io, "$(element):\r\n")
            for sub_file ∈ sub_files
                sub_str = files[prefix*sub_file]
                idx = findfirst("\n", sub_str)[1]
                write(io, sub_str[(idx+1):end])
                write(io, "\r\n")
            end
        end
    end

    # Load the merged text using YAML, this removes duplicate, keeping the data coming last
    return YAML.load(String(take!(io)))
end

"""
    cp_input!(files::AbstractDict{String,String}, dir_src::String, file::String, config::AbstractConfig, storyline::AbstractStoryline)

Reads the input file or the files of the input folder `file` of the original folder into
the dictionary `files` with the paths relative to the base folder as keys, *e.g.*,
`techs.yml` or `techs/techs_a.yml`, and the texts as values. If the storyline is not the
`BaseStoryline`, it also merges the texts with the files of the storyline specific
directory.

## Arguments
- `files::AbstractDict{String,String}` is the dictionary of the texts of the files.
- `dir_src::String` is the root directory containing the default and storyline-specific directories.
- `file::String` is the file name or directory.
- `config::AbstractConfig` is the configuration of the storyline for the given `file`.
- `storyline::AbstractStoryline` is the storyline instance.
"""
function cp_input!(
    files::AbstractDict{String,String},
    dir_src::String,
    file::String,
    config::AbstractConfig,
    storyline::BaseStoryline,
)
    # Extract the file names for simplified utilization later
    file_base = joinpath(dir_src, name_base(storyline), file)

    if isfile(file_base * ".yml")
        files[file*".yml"] = read(file_base * ".yml", String)

    elseif isdir(file_base)
        # Read all sub files of the directory
        for sub_file ∈ filter(endswith(".yml"), readdir(file_base))
            files[file*"/"*sub_file] = read(joinpath(file_base, sub_file), String)
        end
    else
        throw(
            ErrorException(
                "The provided name for `" * file *
                "` is neither a `.yml` file, nor a directory.",
            ),
        )
    end
end
function cp_input!(
    files::AbstractDict{String,String},
    dir_src::String,
    file::String,
    config::AbstractConfig,
    storyline::AbstractStoryline,
)
    # Extract the file names for simplified utilization later
    file_base = joinpath(dir_src, name_base(storyline), file)
    file_story = joinpath(dir_src, name(storyline), file)

    # Merge the corresponding file or read it
    if isfile(file_story * ".yml") && isfile(file_base * ".yml")
        txt_def = read(file_base * ".yml", String)
        txt_story = read(file_story * ".yml", String)
        files[file*".yml"] = merge_yaml(txt_def, txt_story, config; file=file * ".yml")
    elseif isdir(file_story) && isdir(file_base)
        # Get all subfiles for the given type
        sub_files = filter(endswith(".yml"), readdir(file_base))

        # Warn for subfiles that only exist in the storyline directory, as they are ignored
        for sub_file ∈ setdiff(filter(endswith(".yml"), readdir(file_story)), sub_files)
            @warn(
                "The file `$(sub_file)` in the folder `$(file)` of the storyline " *
                "`$(name(storyline))` does not exist in the folder `$(file)` of " *
                "`$(name_base(storyline))`. It is hence ignored.",
            )
        end
        # Merge or read all sub files
        for sub_file ∈ sub_files
            key = file * "/" * sub_file
            txt_def = read(joinpath(file_base, sub_file), String)
            if isfile(joinpath(file_story, sub_file))
                txt_story = read(joinpath(file_story, sub_file), String)
                files[key] = merge_yaml(txt_def, txt_story, config; file=key)
            else
                files[key] = txt_def
            end
        end
    elseif isfile(file_story * ".yml") && isdir(file_base)
        throw(
            ErrorException(
                "The provided `" * file * "` is a folder in the base directory " *
                "$(name_base(storyline)) and a `.yml` file in the storyline directory " *
                "$(name(storyline)). It must be of the same type.",
            ),
        )
    elseif isdir(file_story) && isfile(file_base * ".yml")
        throw(
            ErrorException(
                "The provided `" * file * "` is a `.yml` file in the directory " *
                "$(name_base(storyline)) and a folder in the storyline directory " *
                "$(name(storyline)). It must be of the same type.",
            ),
        )
    else
        cp_input!(files, dir_src, file, config, BaseStoryline(name_base(storyline)))
    end
end

"""
    merge_yaml(txt_def::String, txt_story::String, config::NormalConfig; file::String="")
    merge_yaml(txt_def::String, txt_story::String, config::DeepConfig; file::String="")

Merges the texts of two YAML files and returns the merged text.

!!! tip "Normal merge - NormalConfig"
    It first loads the input texts as dictionaries. Then it merges each
    level 1 element from the specific file into the default file. If an element exists in
    the specific file but not in the default file, it adds that element to the merged dictionary.

    After merging, it finds the default tags (lines in which "&" follows the key) in the
    default text. It stores these tags in a dictionary.

    Finally, it re-adds the tags to the merged dictionary and returns the resulting text.

!!! info "Deep merge - DeepConfig"
    It first retrieves the "&" tags and the "<<: *" tags from the default text and stores
    them in dictionaries. After removing these tags from the input texts, it parses the
    remaining text as nested dictionaries. It then finds the elements from the specific text
    in the default text and updates the values. Finally, it re-adds the tags to the merged
    dictionary and returns the resulting text.

## Arguments
- `txt_def::String` is the text of the default YAML file.
- `txt_story::String` is the text of the specific YAML file.
- `config::AbstractConfig` is the chosen configuration file which defines how the merge is
  to happen.

## Keyword arguments
- `file::String=""` is the name of the file used in the error messages.

## Examples
```julia
merge_yaml(read("default.yml", String), read("specific.yml", String), NormalConfig())
merge_yaml(read("default.yml", String), read("specific.yml", String), DeepConfig())
```
"""
function merge_yaml(
    txt_def::String,
    txt_story::String,
    config::NormalConfig;
    file::String="",
)
    # load the texts
    dict_def = YAML.load(txt_def; dicttype=OrderedDict)
    dict_story = YAML.load(txt_story; dicttype=OrderedDict)

    # merge each level1 element
    dict_dest = Dict()
    for x ∈ keys(dict_def)
        if x ∈ keys(dict_story)
            dict_dest[x] = merge(dict_def[x], dict_story[x])
        else
            dict_dest[x] = dict_def[x]
        end
    end

    # find the default tags in the default text, that is, an `&` directly behind a key
    default_tags = filter(x -> occursin(r"^[^#]*?:\s*&", x), readlines(IOBuffer(txt_def)))
    tags = Dict()
    for l ∈ default_tags
        tmp = split(l, ":"; limit=2)
        tags[rstrip(tmp[1])] = tmp[2]
    end

    # readd the tags and return the text
    return re_add_tags(dict_dest, tags; file)
end
function merge_yaml(
    txt_def::String,
    txt_story::String,
    config::DeepConfig;
    file::String="",
)
    # split the input texts into lines
    lines_def = [x for x ∈ readlines(IOBuffer(txt_def)) if x != ""]
    lines_story = readlines(IOBuffer(txt_story))

    # retrieve the "&" tags directly behind a key
    default_tags = filter(x -> occursin(r"^[^#]*?:\s*&", x), lines_def)
    tags = Dict()
    for l ∈ default_tags
        tmp = split(l, ":"; limit=2)
        tags[rstrip(tmp[1])] = tmp[2]
    end

    # retrieve the "<<: *" tags
    # the <<: tag must be right under the parent for this to work
    default_tags_star = filter(x -> startswith(lstrip(x), "<<:"), lines_def)
    tags_star = Dict()
    for l ∈ unique(default_tags_star)
        i_s = findall(x -> x == l, lines_def)
        for i ∈ i_s
            tags_star[get_path(lines_def, i)] = lines_def[i]
        end
    end

    # remove the tags from the default and storyline file
    lines_def = filter(x -> !startswith(lstrip(x), "<<:"), lines_def)
    lines_story = filter(x -> !startswith(lstrip(x), "<<:"), lines_story)

    # parse them as nested dictionary
    dict_def = YAML.load(join(lines_def, "\n"); dicttype=OrderedDict)
    dict_story = YAML.load(join(lines_story, "\n"); dicttype=OrderedDict)

    # find the elements from spec_file in filedef and update the values
    to_change = traverse_dict(dict_story)
    dict_dest = update_dict(dict_def, to_change)

    # readd the tags and return the text
    return re_add_tags(dict_dest, tags, tags_star; file)
end
