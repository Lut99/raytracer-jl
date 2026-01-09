# VEC3.jl
#   by Lut99
# 
# Description:
#   Implements vector math for 3D vectors.
#


##### LIBRARY #####
"""
Implements a three-dimensional vector and useful math methods.
"""
struct Vec3
    x::Float64
    y::Float64
    z::Float64
end

# Basic math
Base.:-(vec::Vec3) = Vec3(-vec.x, -vec.y, -vec.z)
Base.:+(lhs::Vec3, rhs::Vec3) = Vec3(lhs.x + rhs.x, lhs.y + rhs.y, lhs.z + rhs.z)
Base.:-(lhs::Vec3, rhs::Vec3) = Vec3(lhs.x - rhs.x, lhs.y - rhs.y, lhs.z - rhs.z)
Base.:*(lhs::Vec3, rhs::Vec3) = Vec3(lhs.x * rhs.x, lhs.y * rhs.y, lhs.z * rhs.z)
Base.:*(lhs::Float64, rhs::Vec3) = Vec3(lhs * rhs.x, lhs * rhs.y, lhs * rhs.z)
Base.:*(lhs::Vec3, rhs::Float64) = Vec3(lhs.x * rhs, lhs.y * rhs, lhs.z * rhs)
Base.:/(lhs::Vec3, rhs::Float64) = Vec3(lhs.x / rhs, lhs.y / rhs, lhs.z / rhs)

# Vector math
function vec3_len(vec::Vec3)::Float64
    sqrt(vec.x^2 + vec.y^2 + vec.z^2)
end
function vec3_dot(lhs::Vec3, rhs::Vec3)::Float64
    lhs.x * rhs.x + lhs.y * rhs.y + lhs.z * rhs.z
end
function vec3_cross(lhs::Vec3, rhs::Vec3)::Float64
    Vec3(lhs.y * rhs.z - lhs.z * rhs.y, lhs.z * rhs.x - lhs.x * rhs.z, lhs.x * rhs.y - lhs.y * rhs.x)
end
function vec3_unit(vec::Vec3)::Vec3
    vec / vec3_len(vec)
end
