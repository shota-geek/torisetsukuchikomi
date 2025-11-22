class TweetsController < ApplicationController
  before_action :authenticate_user!, only: [ :new, :create ]
  def index
    search = params[:search]    
    scope = Tweet.includes(:user).order(created_at: :desc)
    if search.present?
      scope = scope.joins(:user).where("kata LIKE :q OR body LIKE :q", q: "%#{search}%")
    end
    @tweets = scope.page(params[:page]).per(4)
    if params[:tag_ids]
      @tweets = []
      params[:tag_ids].each do |key, value|      
        @tweets += Tag.find_by(name: key).tweets if value == "1"
      end
      @tweets.uniq!
    end
    @tweets = Kaminari.paginate_array(@tweets).page(params[:page]).per(3)    
  end

  def new
    @tweet = Tweet.new
  end

  def create
    tweet = Tweet.new(tweet_params)

    tweet.user_id = current_user.id

    if tweet.save
      redirect_to action: "index"
    else
      redirect_to action: "new"
    end
  end

  def edit
    @tweet = Tweet.find(params[:id])
  end

  def update
    tweet = Tweet.find(params[:id])
    if tweet.update(tweet_params)
      redirect_to action: "show", id: tweet.id
    else
      redirect_to action: "new"
    end
  end

  def show
    @tweet = Tweet.find(params[:id])
    @comments = @tweet.comments
    @comment = Comment.new  
  end
  def destroy
    tweet = Tweet.find(params[:id])
    tweet.destroy
    redirect_to action: :index
  end


  private
  def tweet_params
    params.require(:tweet).permit(:kata, :body, :image, :video, tag_ids: [])
  end
end
