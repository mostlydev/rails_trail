module RailsTrail
  class Railtie < Rails::Railtie
    initializer "rails_trail.extend_active_record" do
      ActiveSupport.on_load(:active_record) do
        extend RailsTrail::Navigable::ClassMethods
      end
    end

    initializer "rails_trail.extend_action_controller" do
      ActiveSupport.on_load(:action_controller) do
        extend RailsTrail::Responses::ClassMethods
        include RailsTrail::Responses::InstanceMethods
      end

      ActiveSupport.on_load(:action_controller_api) do
        extend RailsTrail::Responses::ClassMethods
        include RailsTrail::Responses::InstanceMethods
      end
    end

    rake_tasks do
      load "tasks/rails_trail.rake"
    end
  end
end
