# SCENE.jl
#   by Lut99
# 
# Description:
#   Defines a scene definition that describes what we want rendered.
#

import JSON


##### LIBRARY #####
abstract type Background end
function background_color_at(background::Background, ray::Ray)::Pixel
    throw("background_color_at() not implemented for $(typeof(background))")
end

struct BackgroundGradient <: Background
    start_color::Pixel
    end_color::Pixel
end
function background_color_at(background::BackgroundGradient, ray::Ray)::Pixel
    unit_direction::Vec3 = vec3_unit(ray.direction)
    a = 0.5 * (unit_direction.y + 1.0)
    onea = 1.0 - a
    RGBA(
        onea * background.start_color.r + a * background.end_color.r,
        onea * background.start_color.g + a * background.end_color.g,
        onea * background.start_color.b + a * background.end_color.b,
        onea * background.start_color.alpha + a * background.end_color.alpha
    )
end



struct Scene
    background::Background
end



"""
Loads a Scene from the given JSON string.

# Arguments
- `what`: Some string describing what is being parsed. Used only in error messages.
- `raw`: A string with raw JSON that determines the scene to load.

# Returns
A `Scene` that represents what to render.

# Errors
This function can error if `raw `is not valid JSON or if it is missing keys for a Scene.
"""
function scene_from_json(what::String, raw::String)::Scene
    nlines = countlines(IOBuffer(raw))
    @debug("Parsing scene \"$what\" of $nlines line(s)...")

    # Parse as JSON
    obj = JSON.parse(raw)

    # Parse as a scene object
    if !haskey(obj, "background")
        throw("Missing 'background' key in scene \"$what\"")
    end
    background = obj["background"]
    if !haskey(background, "kind")
        throw("Missing 'background.kind' key in scene \"$what\"")
    end
    kind = background["kind"]
    background = if kind == "gradient"
        # Parse the start- and end as color values.
        start_color = rgba_from_json(background["start"])
        end_color = rgba_from_json(background["end"])
        BackgroundGradient(start_color, end_color)
    else
        throw("Unknown background kind \"$kind\"")
    end

    # Done, build the scene
    return Scene(background)
end

"""
Loads a Scene from the given JSON file.

# Arguments
- `path`: The path to the file to load.

# Returns
A `Scene` that represents what to render.

# Errors
This function can error if we failed to read the file at the `path` or if it is not valid JSON or
if it is missing keys for a Scene.
"""
function load_scene(path::String)::Scene
    @debug("Loading scene at \"@path\"...")

    # Load the scene file
    scene_raw = ""
    open(path) do handle
        for line in readlines(handle)
            scene_raw = scene_raw * line * "\n"
        end
    end

    # Attempt to parse it as JSON
    return scene_from_json(path, scene_raw)
end
