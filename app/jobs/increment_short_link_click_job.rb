class IncrementShortLinkClickJob < ApplicationJob
  queue_as :default

  def perform(short_link_id)
    current_time = Time.current

    ShortLink.where(id: short_link_id).update_all([
      "clicks_count = clicks_count + 1, last_clicked_at = ?, updated_at = ?",
      current_time,
      current_time
    ])
  end
end
