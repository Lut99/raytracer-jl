#!/usr/bin/env julia
# RAYTRACE.jl
#   by Lut99
# 
# Description:
#   Script version to run the Raytracer package.
#

# Package setup
using Pkg
Pkg.activate(@__DIR__)
Pkg.instantiate()

# Package imports
using ArgParse
using FileIO
using ImageIO
using Logging
import Raytracer


##### PARSE FUNCTIONS #####
"""
Parses a string as a 'X,Y,Z'-tuple.

# Arguments
- `raw`: The raw string possibly encoding a tuple.

# Returns
The triplet as a Vec3.

# Errors
This function errors if the tuple was invalid.
"""
function parse_pos_tuple(raw::String)::Raytracer.Vec3
    # Find the first `,` to split on
    pos = findfirst(',', raw)
    if pos == nothing
        throw("Expected first ',' in pos tuple \"$raw\"")
    end
    x, rem = (raw[1:pos-1], raw[pos+1:end])
    pos = findlast(',', rem)
    if pos == nothing
        throw("Expected second ',' in pos tuple \"$raw\"")
    end
    y, z = (rem[1:pos-1], rem[pos+1:end])

    # Attempt to parse them as integers
    ix = parse(Float64, x)
    iy = parse(Float64, y)
    iz = parse(Float64, z)

    # Done
    return Raytracer.Vec3(ix, iy, iz)
end

"""
Parses a string as a 'WIDTHxHEIGHT' tuple.

# Arguments
- `raw`: The raw string possibly encoding a tuple.

# Returns
The two values as `Int32`s.

# Errors
This function errors if the tuple was invalid.
"""
function parse_size_tuple(raw::String)::Tuple{UInt32,UInt32}
    # Find the `x` to split on
    pos = findfirst('x', raw)
    if pos == nothing
        throw("Expected 'x' in size tuple \"$raw\"")
    end
    width, height = (raw[1:pos-1], raw[pos+1:end])

    # Attempt to parse them as integers
    iwidth = parse(UInt32, width)
    iheight = parse(UInt32, height)

    # Done
    return (iwidth, iheight)
end





##### ENTRYPOINT #####
"""
    Main function of the script.
    
    # Returns
    The intended exit code of the script.
"""
function main(scene_path::String, output_path::String, camera_pos::Raytracer.Vec3, camera_size::Tuple{UInt32,UInt32})::Int32
    @debug("Arguments:\n     - scene_path  = \"$scene_path\"\n     - output_path = \"$output_path\"\n     - camera_pos  = $camera_pos\n     - camera_size = $camera_size")

    # Load the scene file
    scene = Raytracer.load_scene(scene_path)

    # Build the camera
    camera = Raytracer.camera_new(camera_pos, camera_size)

    # Render!
    image = Raytracer.render_scene(scene, camera)

    # Write
    save(output_path, image.data)

    # Done
    return 0
end



# Actual entrypoint
# <https://stackoverflow.com/a/45599804>
if abspath(PROGRAM_FILE) == @__FILE__
    # Define arguments
    # <https://argparsejl.readthedocs.io/en/latest/argparse.html>
    s = ArgParseSettings()
    @add_arg_table s begin
        "--debug"
        help = "If given, prints additional log statements useful for debugging."
        action = :store_true
        "--output", "-o"
        help = "The path to write the output PNG image to."
        arg_type = String
        default = "./output.png"
        "--pos", "-p"
        help = "The position as a camera, given as an X,Y,Z-triplet."
        arg_type = String
        default = "0,0,0"
        "--size", "-s"
        help = "The size of the image, given as a WIDTHxHEIGHT pair."
        arg_type = String
        default = "1920x1080"

        "SCENE"
        help = "Path to the scene file to render."
        arg_type = String
        required = true
    end

    # Parse arguments
    parsed_args = parse_args(ARGS, s)
    pos = parse_pos_tuple(parsed_args["pos"])
    size = parse_size_tuple(parsed_args["size"])

    # Setup the logger
    logger = ConsoleLogger(stderr, if parsed_args["debug"]
        Logging.Debug
    else
        Logging.Info
    end)
    global_logger(logger)

    # Run main with them
    exit(main(parsed_args["SCENE"], parsed_args["output"], pos, size))
end
