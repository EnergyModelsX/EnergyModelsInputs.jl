"""
    merge_case!(dir::String, casetype::AbstractInputCase, storyline::AbstractStoryline)

Merges the different YAML files into a single large file to allow for the application of the
merge key (default) concept of the YAML language. The single file has the suffix `_merged`.

The default approach for an [`AbstractInputCase`](@ref) utilizes the order specified in
[`merge_names`](@ref).

# Arguments
- `dir::String` is the directory where the YAML files are located.
- `casetype::AbstractInputCase` is the specified input case file.
- `storyline` is the storyline object.
"""
function merge_case!(
    dir::String,
    casetype::AbstractInputCase,
    storyline::AbstractStoryline,
)
    case_name = name(casetype)
    open(joinpath(dir, case_name * "_merged.yml"), "w") do file
        # Add all the standard files where we do not have to worry about modifying the
        # entries when utilizing a directory
        for file_name ∈ merge_names(casetype)
            file_dest = joinpath(dir, file_name)
            if isfile(file_dest * ".yml")
                write(file, read(file_dest * ".yml", String))
                write(file, "\n")
            else
                sub_files = filter(endswith(".yml"), readdir(file_dest))

                # Write all sub files into
                for sub_file ∈ sub_files
                    write(file, read(joinpath(file_dest, sub_file), String))
                    write(file, "\r\n")
                end
            end
        end

        # Add the case file
        case_dest = joinpath(dir, case_name)
        if isfile(case_dest * ".yml")
            write(file, read(case_dest * ".yml", String))
            write(file, "\n")
        else
            # Add the settings file, if present
            if isfile(joinpath(case_dest, "settings.yml"))
                write(file, read(joinpath(case_dest, "settings.yml"), String))
                write(file, "\n")
            end

            # Identify all subfiles for `AbstractElement`s and iterate through them
            case_files = filter(endswith(".yml"), readdir(case_dest))
            for element ∈ element_names(casetype)

                # Identify the files for a given type
                sub_files = filter(startswith(element), case_files)
                !isempty(sub_files) && write(file, "$(element):\r\n")
                for sub_file ∈ sub_files
                    sub_str = read(joinpath(case_dest, sub_file), String)
                    idx = findfirst("\n", sub_str)[1]
                    write(file, sub_str[(idx+1):end])
                    write(file, "\r\n")
                end
            end
        end
    end
    # Load the merged file using YAML, this removes duplicate, keeping the data coming last
    merged_data = YAML.load_file(joinpath(dir, case_name * "_merged.yml"))

    # Save this cleaned data as a yml file
    YAML.write_file(joinpath(dir, case_name * "_merged.yml"), merged_data)
end

"""
    cp_input!(
        dir_src::String,
        dir_dest::String,
        file::String,
        config::AbstractConfig,
        storyline::AbstractStoryline,
    )

Copy the input files from the original folder into a new folder for the subsequent merging
of the files. If the storyline is not the `BaseStoryline`, it also merges the YAML files
based on the provided storyline specific directory.

# Arguments
- `dir_src::String` is the root directory containing the default and storyline-specific directories.
- `dir_dest::String` is the location of the merged data.
- `file::String` is the file name or directory.
- `config::AbstractConfig` is the configuration of the storyline for the given `file`.
- `storyline::AbstractStoryline` is the storyline instance.
"""
function cp_input!(
    dir_src::String,
    dir_dest::String,
    file::String,
    config::AbstractConfig,
    storyline::BaseStoryline,
)
    # Extract the file names for simplified utilization later
    file_base = joinpath(dir_src, name_base(storyline), file)
    file_dest = joinpath(dir_dest, file)

    if isfile(file_base * ".yml")
        cp(file_base * ".yml", file_dest * ".yml"; force=true)

    elseif isdir(file_base)
        # Get all subfiles for the given type and crate the new directory
        sub_files = filter(endswith(".yml"), readdir(file_base))
        mkpath(file_dest)

        # Copy all sub files into a new folder
        for sub_file ∈ sub_files
            cp(
                joinpath(file_base, sub_file),
                joinpath(file_dest, sub_file);
                force=true,
            )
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
    dir_src::String,
    dir_dest::String,
    file::String,
    config::AbstractConfig,
    storyline::AbstractStoryline,
)
    # Extract the file names for simplified utilization later
    file_base = joinpath(dir_src, name_base(storyline), file)
    file_story = joinpath(dir_src, name(storyline), file)
    file_dest = joinpath(dir_dest, file)

    # Merge the corresponding file or copy it
    if isfile(file_story * ".yml") && isfile(file_base * ".yml")
        merge_yaml!(file_base * ".yml", file_story * ".yml", file_dest * ".yml", config)
    elseif isdir(file_story) && isdir(file_base)
        # Get all subfiles for the given type and crate the new directory
        sub_files = filter(endswith(".yml"), readdir(file_base))
        mkpath(file_dest)

        # Warn for subfiles that only exist in the storyline directory, as they are ignored
        for sub_file ∈ setdiff(filter(endswith(".yml"), readdir(file_story)), sub_files)
            @warn(
                "The file `$(sub_file)` in the folder `$(file)` of the storyline " *
                "`$(name(storyline))` does not exist in the folder `$(file)` of " *
                "`$(name_base(storyline))`. It is hence ignored.",
            )
        end
        # Copy all sub files into a new folder
        for sub_file ∈ sub_files
            if isfile(joinpath(file_story, sub_file))
                merge_yaml!(
                    joinpath(file_base, sub_file),
                    joinpath(file_story, sub_file),
                    joinpath(file_dest, sub_file),
                    config,
                )
            else
                cp(
                    joinpath(file_base, sub_file),
                    joinpath(file_dest, sub_file);
                    force=true,
                )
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
        cp_input!(dir_src, dir_dest, file, config, BaseStoryline(name_base(storyline)))
    end
end

"""
    merge_yaml!(file_def::String, file_story::String, file_out::String, config::NormalConfig)
    merge_yaml!(file_def::String, file_story::String, file_out::String, config::DeepConfig)

Merge two YAML files into a single output file.

!!! tip "Normal merge - NormalConfig"
    It first loads the contents of the input files as dictionaries. Then it merges each
    level 1 element from the specific file into the default file. If an element exists in
    the specific file but not in the default file, it adds that element to the merged dictionary.

    After merging, it reads the default file as text and finds the default tags (lines in
    which "&" follows the key) in the default file. It stores these tags in a dictionary.

    Finally, it re-adds the tags to the merged dictionary and saves the result to the output
    file.

!!! info "Deep merge - DeepConfig"
    It first reads the contents
    of the input files as text. Then it retrieves the "&" tags and the "<<: *" tags from the
    default file and stores them in dictionaries. After removing these tags from the input
    files, it parses the remaining text as nested dictionaries. It then finds the elements
    from the specific file in the default file and updates the values. Finally, it re-adds
    the tags to the merged dictionary and saves the result to the output file.

# Arguments
- `file_def::String` is the path to the default YAML file.
- `file_story::String` is the path to the specific YAML file.
- `file_out::String` is the path to the output file where the result will be written.
- `config::AbstractConfig` is the chosen configuration file which defines how the merge is
  to happen.

# Examples
```julia
merge_yaml!("default.yaml", "specific.yaml", "output.yaml", NormalConfig())
merge_yaml!("default.yaml", "specific.yaml", "output.yaml", DeepConfig())
```
"""
function merge_yaml!(
    file_def::String,
    file_story::String,
    file_out::String,
    config::NormalConfig,
)
    # load files
    dict_def = YAML.load_file(file_def; dicttype=OrderedDict)
    dict_story = YAML.load_file(file_story; dicttype=OrderedDict)

    # merge each level1 element
    dict_dest = Dict()
    for x ∈ keys(dict_def)
        if x ∈ keys(dict_story)
            dict_dest[x] = merge(dict_def[x], dict_story[x])
        else
            dict_dest[x] = dict_def[x]
        end
    end

    # read the default file as txt
    txt_def = open(file_def) do f
        readlines(f)
    end

    # find the default tags in the default file, that is, an `&` directly behind a key
    default_tags = filter(x -> occursin(r"^[^#]*?:\s*&", x), txt_def)
    tags = Dict()
    for l ∈ default_tags
        tmp = split(l, ":"; limit=2)
        tags[rstrip(tmp[1])] = tmp[2]
    end

    # readd the tags and save the file
    re_add_tags!(file_out, dict_dest, tags)
end
function merge_yaml!(
    file_def::String,
    file_story::String,
    file_out::String,
    config::DeepConfig,
)
    # read the input file as txt
    txt_def = open(file_def) do f
        readlines(f)
    end
    txt_def = [x for x ∈ txt_def if x != ""]
    txt_story = open(file_story) do f
        readlines(f)
    end

    # retrieve the "&" tags directly behind a key
    default_tags = filter(x -> occursin(r"^[^#]*?:\s*&", x), txt_def)
    tags = Dict()
    for l ∈ default_tags
        tmp = split(l, ":"; limit=2)
        tags[rstrip(tmp[1])] = tmp[2]
    end

    # retrieve the "<<: *" tags
    # the <<: tag must be right under the parent for this to work
    default_tags_star = filter(x -> startswith(lstrip(x), "<<:"), txt_def)
    tags_star = Dict()
    for l ∈ unique(default_tags_star)
        i_s = findall(x -> x == l, txt_def)
        for i ∈ i_s
            tags_star[get_path(txt_def, i)] = txt_def[i]
        end
    end

    # remove the tags from the default and storyline file
    txt_def = filter(x -> !startswith(lstrip(x), "<<:"), txt_def)
    txt_story = filter(x -> !startswith(lstrip(x), "<<:"), txt_story)

    # parse them as nested dictionary
    dict_def = YAML.load(join(txt_def, "\n"); dicttype=OrderedDict)
    dict_story = YAML.load(join(txt_story, "\n"); dicttype=OrderedDict)

    # find the elements from spec_file in filedef and update the values
    to_change = traverse_dict(dict_story)
    dict_dest = update_dict(dict_def, to_change)

    # readd the tags and save the file
    re_add_tags!(file_out, dict_dest, tags, tags_star)
end
