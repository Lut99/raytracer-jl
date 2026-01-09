# IMAGE.jl
#   by Lut99
# 
# Description:
#   Defines the concepts of images to which we can render.
#

using ImageCore


##### LIBRARY #####
const Pixel = RGBA{FixedPointNumbers.N0f8}



"""
Parses an RGBA from a JSON object.

# Arguments
- `json`: Some JSON array to parse.

# Returns
A new RGBA that contains the RGBA values.

# Errors
This function throws an error if the `json` was not an array of integers 0 <= int <= 255 of exactly
length 4.
"""
function rgba_from_json(json::Any)::Pixel
    if typeof(json) != Vector{Any}
        throw("Cannot parse \"$json\" as an RGBA color (expected an array)")
    end
    len = length(json)
    if len != 4
        throw("Cannot parse \"$json\" as an RGBA color (expected an array of exactly 4 values, got $len values)")
    end
    values = []
    for value in json
        if typeof(value) != Int
            throw("Cannot parse \"$json\" as an RGBA color (expected an array of integers)")
        end
        if value < 0 || value > 255
            throw("Cannot parse \"$json\" as an RGBA color (expected an array of integers 0 <= int <= 255)")
        end
        push!(values, convert(Float64, value) / 255.0)
    end
    res = Pixel(values[1], values[2], values[3], values[4])
    @debug("Parsed $json as $res")
    return res
end



"""
Defines a concept of an image.

This is essentially a three-dimensional array with dimensions (image width x image height x
channels). By default, images have four channels listed as (Red, Green, Blue, Alpha).
"""
struct Image
    data::Matrix{Pixel}
end

"""
Constructor for an Image.
"""
function image_new(size::Tuple{UInt32,UInt32})::Image
    Image(fill(RGBA(0.0, 0.0, 0.0, 1.0), size[2], size[1]))
end
