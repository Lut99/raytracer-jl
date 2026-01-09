# CAMERA.jl
#   by Lut99
# 
# Description:
#   Defines a camera that keeps track of focal points and is responsible for
#   casting rays.
#

using ResumableFunctions


##### LIBRARY #####
"""
Defines an object for tracking focal point information and casting rays.
"""
struct Camera
    pos::Vec3
    size::Tuple{UInt32,UInt32}
    # Computed
    pixel_delta_u::Vec3
    pixel_delta_v::Vec3
    pixel100_loc::Vec3
end



"""
Constructor for a Camera.
"""
function camera_new(pos::Vec3, size::Tuple{UInt32,UInt32})::Camera
    # Do some math beforehand
    focal_length = 1.0
    viewport_height = 2.0
    viewport_width = viewport_height * (convert(Float64, size[1]) / convert(Float64, size[2]))

    # Calculate the vectors across the horizontal and down the vertical viewport edges.
    viewport_u = Vec3(viewport_width, 0, 0)
    viewport_v = Vec3(0, -viewport_height, 0)

    # Calculate the horizontal and vertical delta vectors from pixel to pixel.
    pixel_delta_u = viewport_u / convert(Float64, size[1])
    pixel_delta_v = viewport_v / convert(Float64, size[2])

    # Calculate the location of the upper left pixel.
    viewport_upper_left = pos - Vec3(0, 0, focal_length) - viewport_u / 2.0 - viewport_v / 2.0
    pixel00_loc = viewport_upper_left + 0.5 * (pixel_delta_u + pixel_delta_v)

    # Initialize the camera
    Camera(pos, size, pixel_delta_u, pixel_delta_v, pixel00_loc)
end

"""
Generates rays casted by the camera.
"""
@resumable function camera_cast(camera::Camera)::Tuple{UInt32,UInt32,Ray}
    for y in 1:camera.size[2]
        for x in 1:camera.size[1]
            # Compute the ray to cast
            pixel_center = camera.pixel100_loc + (convert(Float64, x - 1) * camera.pixel_delta_u) + (convert(Float64, y - 1) * camera.pixel_delta_v)
            ray_direction = pixel_center - camera.pos
            @yield (x, y, Ray(camera.pos, ray_direction))
        end
    end
end
