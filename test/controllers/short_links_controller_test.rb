require "test_helper"

class ShortLinksControllerTest < ActionDispatch::IntegrationTest
  test "creates a short link from the home page" do
    assert_difference("ShortLink.count", 1) do
      post short_links_path, params: {
        short_link: {
          original_url: "https://example.com/posts/url-shortener",
          custom_slug: "",
          expires_at: 2.days.from_now.change(sec: 0)
        }
      }
    end

    assert_redirected_to root_path
    follow_redirect!
    assert_match "Short link created successfully.", response.body
  end

  test "shows a short link" do
    get short_link_path(short_links(:active))

    assert_response :success
    assert_match short_links(:active).original_url, response.body
  end

  test "deletes a short link" do
    assert_difference("ShortLink.count", -1) do
      delete short_link_path(short_links(:custom))
    end

    assert_redirected_to root_path
  end
end
