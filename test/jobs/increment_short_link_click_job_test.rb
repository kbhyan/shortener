require "test_helper"

class IncrementShortLinkClickJobTest < ActiveSupport::TestCase
  test "increments click count and updates last clicked at" do
    short_link = short_links(:active)
    previous_time = short_link.last_clicked_at

    assert_difference -> { short_link.reload.clicks_count }, 1 do
      IncrementShortLinkClickJob.perform_now(short_link.id)
    end

    assert short_link.reload.last_clicked_at.present?
    assert_not_equal previous_time, short_link.last_clicked_at
  end
end
