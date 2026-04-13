class RedirectsController < ApplicationController
  CLICK_DEDUP_TTL = 2.seconds

  def show
    @redirect_target = ShortLink.fetch_redirect_target(params[:slug])

    if @redirect_target.blank?
      render :not_found, status: :not_found
    elsif expired_redirect_target?(@redirect_target)
      render :expired, status: :gone, layout: false
    else
      track_click(@redirect_target[:id])
      redirect_to @redirect_target[:original_url], allow_other_host: true, status: :found
    end
  end

  private

  def expired_redirect_target?(redirect_target)
    redirect_target[:expires_at].present? && redirect_target[:expires_at] <= Time.current
  end

  def track_click(short_link_id)
    return if recently_tracked_click?(short_link_id)

    Rails.cache.write(click_dedup_cache_key(short_link_id), true, expires_in: CLICK_DEDUP_TTL)
    IncrementShortLinkClickJob.perform_later(short_link_id)
  end

  def recently_tracked_click?(short_link_id)
    Rails.cache.exist?(click_dedup_cache_key(short_link_id))
  end

  def click_dedup_cache_key(short_link_id)
    "short_links/click_dedup/#{short_link_id}/#{request.remote_ip}/#{request.user_agent}"
  end
end
