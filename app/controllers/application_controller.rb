# Base class for every controller. Anything defined here is inherited by all of them.
class ApplicationController < ActionController::Base
  # Mixin added by `bin/rails generate authentication`: every page requires a
  # signed-in user unless a controller calls allow_unauthenticated_access.
  include Authentication

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  private
    # Used as a before_action on admin-only pages. `&.` (safe navigation) returns
    # nil instead of raising if nobody is signed in.
    def require_admin
      return if Current.user&.admin?

      redirect_to root_path, alert: "Only administrators can do that."
    end
end
