require "rails_helper"

RSpec.describe "Users::Sessions", type: :request do
  let(:user) { create(:user) }
  let!(:user_status) { create(:user_status, owner: user) }

  describe "POST /users/sign_in" do
    it "正しい認証情報ならログインできる" do
      post user_session_path, params: {
        user: {
          email: user.email,
          password: "password"
        }
      }

      expect(response).to be_redirect
      expect(flash[:notice]).to eq("ログインしました")
    end

    it "パスワードが間違っている場合は共通のエラーを表示する" do
      post user_session_path, params: {
        user: {
          email: user.email,
          password: "wrong_password"
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(flash[:alert]).to eq("メールアドレスまたはパスワードが正しくありません")
      expect(response.body).to include("メールアドレスまたはパスワードが正しくありません")
    end

    it "存在しないメールアドレスでも同じエラーを表示する" do
      post user_session_path, params: {
        user: {
          email: "unknown@example.com",
          password: "password"
        }
      }

      expect(flash[:alert])
        .to eq("メールアドレスまたはパスワードが正しくありません")
    end

    it "管理者はログイン後に管理画面へ遷移する" do
      admin = create(:user, :admin, email: "admin@example.com")
      create(:user_status, owner: admin)

      post user_session_path, params: {
        user: {
          email: admin.email,
          password: "password"
        }
      }

      expect(response).to redirect_to(admin_root_path)
    end

    context "検証用ユーザーの場合" do
      let(:user) do
        create(:user, :tester)
      end

      let(:login_params) do
        {
          user: {
            email: user.email,
            password: "password"
          }
        }
      end

      it "ログイン成功のたびに10EXPを獲得する" do
        post user_session_path, params: login_params

        expect(response).to redirect_to(mypage_path)
        expect(user_status.reload.experience).to eq(10)

        delete destroy_user_session_path

        post user_session_path, params: login_params

        expect(user_status.reload).to have_attributes(
          experience: 20,
          login_count: 1
        )
      end

      it "ログイン失敗時にはEXPを付与しない" do
        post user_session_path, params: {
          user: {
            email: user.email,
            password: "wrong_password"
          }
        }

        expect(user_status.reload.experience).to eq(0)
      end

      it "ページ再読み込みではEXPが増えない" do
        post user_session_path, params: login_params

        experience = user_status.reload.experience

        2.times { get mypage_path }

        expect(user_status.reload.experience).to eq(experience)
      end

      it "ログイン状態を維持した翌日のアクセスでもEXPと日数を更新する" do
        post user_session_path, params: login_params

        user_status.update!(
          last_login_date: Date.yesterday
        )

        get mypage_path

        expect(user_status.reload).to have_attributes(
          login_count: 2,
          login_streak: 2,
          experience: 20
        )
      end
    end
  end
end
