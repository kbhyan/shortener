class ShortLinksController < ApplicationController
  before_action :set_short_link, only: %i[show destroy]

  def index
    @short_link = ShortLink.new
    load_short_links
  end

  def create
    @short_link = ShortLink.new(short_link_params)

    if @short_link.save
      redirect_to root_path, notice: "Short link created successfully."
    else
      load_short_links
      render :index, status: :unprocessable_entity
    end
  end

  def show
  end

  def destroy
    @short_link.destroy
    redirect_to root_path, notice: "Short link deleted."
  end

  private

  def set_short_link
    @short_link = ShortLink.find(params[:id])
  end

  def load_short_links
    @short_links = ShortLink.recent_first
  end

  def short_link_params
    params.require(:short_link).permit(:original_url, :custom_slug, :expires_at)
  end
end
