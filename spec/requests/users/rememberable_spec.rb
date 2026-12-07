require "rails_helper"

RSpec.describe "Users::Rememberable", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  let(:user) { create(:user) }
  let!(:user_status) { create(:user_status, owner: user) }
  let(:cookie_name) { "remember_user_token" }

  describe "Remember Cookieの発行" do
    it "チェックありでログインするとCookieが発行される" do
      login_with_remember_me

      expect(response).to redirect_to(mypage_path)
      expect(cookies[cookie_name]).to be_present
      expect(user.reload.remember_created_at).to be_present
    end

    it "チェックなしでログインするとCookieが発行されない" do
      login_with_remember_me(remember_me: "0")

      expect(response).to redirect_to(mypage_path)
      expect(cookies[cookie_name]).to be_blank
      expect(user.reload.remember_created_at).to be_nil
    end

    it "ログイン失敗時にはCookieが発行されない" do
      login_with_remember_me(password: "wrong_password")

      expect(response).to have_http_status(:unprocessable_content)
      expect(cookies[cookie_name]).to be_blank
      expect(user.reload.remember_created_at).to be_nil
    end
  end

  describe "ログイン状態の復元" do
    it "Sessionが失われてもCookieがあれば自動認証される" do
      login_with_remember_me

      browser = browser_with_remember_cookie(cookies[cookie_name])

      browser.get mypage_path

      expect(browser.response).to have_http_status(:ok)
    end

    it "SessionとRemember Cookieがなければログインが必要になる" do
      login_with_remember_me(remember_me: "0")

      browser = open_session
      browser.get mypage_path

      expect(browser.response).to have_http_status(:redirect)
      expect(browser.response.location).to eq(new_user_session_url)
    end
  end

  describe "ログイン保持期間" do
    it "29日後でもCookieによる自動認証ができる" do
      login_with_remember_me
      token = cookies[cookie_name]

      travel 29.days do
        browser = browser_with_remember_cookie(token)

        browser.get mypage_path

        expect(browser.response).to have_http_status(:ok)
      end
    end

    it "30日の保持期間を過ぎると自動認証できない" do
      login_with_remember_me
      token = cookies[cookie_name]

      travel 30.days + 1.minute do
        browser = browser_with_remember_cookie(token)

        browser.get mypage_path

        expect(browser.response).to have_http_status(:redirect)
        expect(browser.response.location).to eq(new_user_session_url)
      end
    end
  end

  describe "ログアウト時のCookieの無効化" do
    it "ログアウトするとCookieが削除される" do
      login_with_remember_me

      expect(cookies[cookie_name]).to be_present

      delete destroy_user_session_path

      expect(cookies[cookie_name]).to be_blank
      expect(user.reload.remember_created_at).to be_nil
    end

    it "ログアウト後は以前発行されたCookieで自動認証できない" do
      login_with_remember_me
      token = cookies[cookie_name]

      delete destroy_user_session_path

      browser = browser_with_remember_cookie(token)
      browser.get mypage_path

      expect(browser.response).to have_http_status(:redirect)
      expect(browser.response.location).to eq(new_user_session_url)
    end
  end

  describe "ログイン日数・経験値への影響" do
    it "同日の自動認証ではログイン日数やEXPが増えない" do
      login_with_remember_me
      follow_redirect!

      browser = browser_with_remember_cookie(cookies[cookie_name])

      expect {
        browser.get mypage_path
      }.not_to change {
        user_status.reload.attributes.values_at(
          "login_count",
          "experience"
        )
      }

      expect(browser.response).to have_http_status(:ok)
    end

    it "翌日の自動認証ではログイン日数とEXPが更新される" do
      login_with_remember_me
      follow_redirect!
      token = cookies[cookie_name]

      travel 1.day do
        browser = browser_with_remember_cookie(token)

        expect {
          browser.get mypage_path
        }.to change {
          user_status.reload.login_count
        }.by(1).and change {
          user_status.reload.experience
        }.by(10)

        expect(browser.response).to have_http_status(:ok)
        expect(user_status.reload.last_login_date).to eq(Date.current)
      end
    end

    context "検証用ユーザーの場合" do
      let(:user) { create(:user, :tester) }

      it "同日の自動認証ではログイン成功時のEXPを付与しない" do
        login_with_remember_me
        follow_redirect!

        browser = browser_with_remember_cookie(cookies[cookie_name])

        expect {
          browser.get mypage_path
        }.not_to change {
          user_status.reload.experience
        }

        expect(browser.response).to have_http_status(:ok)
      end
    end
  end

  # テスト用ヘルパーメソッド

  def login_with_remember_me(remember_me: "1", password: "password")
    post user_session_path, params: {
      user: {
        email: user.email,
        password: password,
        remember_me: remember_me
      }
    }
  end

  def browser_with_remember_cookie(token)
    open_session do |browser|
      browser.cookies[cookie_name] = token
    end
  end
end
