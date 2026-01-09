# RAYTRACER.jl
#   by Lut99
#  
# Description:
#   A test project running a simple raytracer to experiment with Julia and
#   distributed computing.
#

module Raytracer
    @info("Raytracer v0.1.0")

    # Include other files
    include("Vec3.jl")
    include("Ray.jl")
    include("Camera.jl")
    include("Image.jl")
    include("Scene.jl")

    # Define toplevel functions
    """
    Renders a scene to an image.
    
    # Arguments
    - `scene`: A `Scene` describing what to render.
    - `cam`: A `Camera` describing how to look at the scene.
    
    # Returns
    An `Image` that contains the rendered image.
    """
    function render_scene(scene::Scene, cam::Camera)::Image
        image = image_new(cam.size)
        for iter in camera_cast(cam)
            x, y, ray = iter

            # Get the color of the background at this pixel
            image.data[y, x] = background_color_at(scene.background, ray)
        end
        image
    end
    export render_scene
end
