require "test_helper"

class RedirectsControllerTest < ActionDispatch::IntegrationTest
  test "redirects an active slug and enqueues click tracking" do
    short_link = short_links(:active)

    assert_enqueued_with(job: IncrementShortLinkClickJob, args: [ short_link.id ]) do
      get short_path(short_link.slug)
    end

    assert_redirected_to short_link.original_url
  end

  test "does not enqueue duplicate click tracking for immediate repeat requests" do
    short_link = short_links(:active)
    headers = { "User-Agent" => "Duplicate Click Test" }

    assert_enqueued_jobs 1, only: IncrementShortLinkClickJob do
      get short_path(short_link.slug), headers: headers
      get short_path(short_link.slug), headers: headers
    end
  end

  test "returns gone for an expired slug" do
    get short_path(short_links(:expired).slug)

    assert_response :gone
    assert_match "This link has expired", response.body
  end

  test "returns not found for a missing slug" do
    get short_path("missing-slug")

    assert_response :not_found
    assert_match "This short link does not exist", response.body
  end
end
