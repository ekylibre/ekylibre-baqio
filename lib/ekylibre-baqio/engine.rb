module EkylibreBaqio
  class Engine < ::Rails::Engine
    initializer :ekylibre_baqio_i18n do |app|
      app.config.i18n.load_path += Dir[EkylibreBaqio::Engine.root.join('config', 'locales', '**', '*.yml')]
    end

    initializer :ekylibre_baqio_beehive do |app|
      app.config.x.beehive.cell_controller_types << :last_sales_baqio
    end

    initializer :add_baqio_partials do |_app|
      Ekylibre::View::Addon.add(:extensions_content_top, 'backend/sales/synchro', to: 'backend/sales#index')
    end

    # Runs once the application is initialized: the integration and the jobs are
    # autoloaded (Zeitwerk) and the core has written the theme addons file.
    config.after_initialize do
      Baqio::BaqioIntegration.on_check_success do
        BaqioFetchUpdateCreateJob.perform_later
      end

      Baqio::BaqioIntegration.run every: :day do
        if Integration.find_by(nature: 'baqio').present? && !FinancialYearExchange.opened.present?
          BaqioFetchUpdateCreateJob.perform_now
        end
      end

      # Deferred classic script loaded after the application ones (Propshaft serves app/assets/javascripts)
      Ekylibre::Plugin.javascripts << 'baqio.js' unless Ekylibre::Plugin.javascripts.include?('baqio.js')

      # Theme addon: tmp/plugins/theme-addons/themes/tekyla/plugins.scss is imported by the
      # tekyla theme (Dart Sass), the engine stylesheets being in its load paths
      file = Rails.root.join('tmp', 'plugins', 'theme-addons', 'themes', 'tekyla', 'plugins.scss')
      import = '@import "baqio/tekyla/main";'
      if file.exist? && !file.read.include?(import)
        File.open(file, 'a') { |f| f.puts(import) }
      end
    end
  end
end
