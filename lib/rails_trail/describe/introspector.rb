module RailsTrail
  module Describe
    class Introspector
      def initialize(rails_app: Rails.application)
        @app = rails_app
      end

      def introspect
        {
          service_name: RailsTrail.configuration.service_name,
          routes: introspect_routes,
          models: introspect_models
        }
      end

      private

      def introspect_routes
        prefix = RailsTrail.configuration.api_prefix
        @app.routes.routes.filter_map do |route|
          path = route.path.spec.to_s.gsub("(.:format)", "")
          next unless path.start_with?(prefix)

          verb = route.verb.to_s.presence
          verb = verb.scan(/[A-Z]+/).first if verb && !verb.match?(/\A[A-Z]+\z/)
          action = route.defaults[:action]
          controller = route.defaults[:controller]

          {
            method: verb || "GET",
            path: path,
            action: [controller, action].compact.join("#")
          }
        end
      end

      def introspect_models
        ActiveRecord::Base.descendants.filter_map do |model|
          next unless model.respond_to?(:trail_definition) && model.trail_definition

          defn = model.trail_definition
          data = { name: model.name, states: [], transitions: [], manual_moves: [] }

          if model.respond_to?(:aasm)
            data[:states] = model.aasm.states.map { |s| s.name.to_s }
            model.aasm.events.each do |event|
              event.transitions.each do |t|
                Array(t.from).each do |from_state|
                  data[:transitions] << {
                    event: event.name.to_s,
                    from: from_state.to_s,
                    to: t.to.to_s
                  }
                end
              end
            end
          end

          defn.manual_moves.each do |mm|
            data[:manual_moves] << {
              state: mm[:state],
              action: mm[:action],
              description: mm[:description]
            }
          end

          data
        end
      end
    end
  end
end
