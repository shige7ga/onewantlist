require "rails_helper"

RSpec.describe "Admin::Users", type: :request do
  let(:admin) do
    create(:user, :admin, email: "admin@example.com")
  end

  let!(:general) do
    create(:user, email: "general@example.com")
  end

  let!(:tester) do
    create(:user, :tester, email: "tester@example.com")
  end

  before do
    create(:user_status, owner: admin)
    sign_in admin
  end

  describe "GET /admin/users" do
    it "管理者はユーザー一覧を表示できる" do
      get admin_users_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(general.email)
      expect(response.body).to include(tester.email)
    end

    it "一般ユーザーはアクセスできない" do
      sign_out admin
      create(:user_status, owner: general)
      sign_in general

      get admin_users_path

      expect(response).to redirect_to(mypage_path)
    end

    it "検証用ユーザーはアクセスできない" do
      sign_out admin
      create(:user_status, owner: tester)
      sign_in tester

      get admin_users_path

      expect(response).to redirect_to(mypage_path)
    end

    it "未ログインユーザーはアクセスできない" do
      sign_out admin

      get admin_users_path

      expect(response).to redirect_to(
        new_user_session_path
      )
    end
  end

  describe "PATCH /admin/users/:id/update_role" do
    it "一般ユーザーを検証用ユーザーに変更できる" do
      patch update_role_admin_user_path(general),
            params: { user: { role: "tester" } }

      expect(general.reload).to be_tester
      expect(response).to redirect_to(admin_users_path)
    end

    it "検証用ユーザーを一般ユーザーに変更できる" do
      patch update_role_admin_user_path(tester),
            params: { user: { role: "general" } }

      expect(tester.reload).to be_general
      expect(response).to redirect_to(admin_users_path)
    end

    it "管理者のロールは変更できない" do
      patch update_role_admin_user_path(admin),
            params: { user: { role: "general" } }

      expect(admin.reload).to be_admin
      expect(response).to redirect_to(mypage_path)
    end

    it "adminロールを指定しても変更できない" do
      patch update_role_admin_user_path(general),
            params: { user: { role: "admin" } }

      expect(general.reload).to be_general
      expect(response).to redirect_to(admin_users_path)
    end

    it "存在しないロールを指定しても変更できない" do
      patch update_role_admin_user_path(general),
            params: { user: { role: "invalid" } }

      expect(general.reload).to be_general
      expect(response).to redirect_to(admin_users_path)
    end

    it "一般ユーザーは他人のロールを変更できない" do
      sign_out admin
      create(:user_status, owner: general)
      sign_in general

      patch update_role_admin_user_path(tester),
            params: { user: { role: "general" } }

      expect(tester.reload).to be_tester
      expect(response).to redirect_to(mypage_path)
    end

    it "検証用ユーザーは他人のロールを変更できない" do
      sign_out admin
      create(:user_status, owner: tester)
      sign_in tester

      patch update_role_admin_user_path(general),
            params: { user: { role: "tester" } }

      expect(general.reload).to be_general
      expect(response).to redirect_to(mypage_path)
    end

    it "未ログインユーザーはロールを変更できない" do
      sign_out admin

      patch update_role_admin_user_path(general),
            params: { user: { role: "tester" } }

      expect(general.reload).to be_general
      expect(response).to redirect_to(
        new_user_session_path
      )
    end
  end
end
