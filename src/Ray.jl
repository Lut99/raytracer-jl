# RAY.jl
#   by Lut99
# 
# Description:
#   Defines how rays look like.
#


##### LIBRARY #####
"""
Defines a ray being cast from an origin and with a direction.

Classic linear algebra stuff.
"""
struct Ray
    origin::Vec3
    direction::Vec3
end

"Computes a point along the ray with a given distance `t`."
function ray_at(ray::Ray, t::Float64)::Vec3
    ray.origin + t * ray.direction
end
