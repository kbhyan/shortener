ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require "active_job/test_helper"

module ActiveSupport
  class TestCase
    parallelize(workers: :number_of_processors)
    fixtures :all
    include ActiveJob::TestHelper

    setup do
      clear_enqueued_jobs
      clear_performed_jobs
      Rails.cache.clear
    end
  end
end
