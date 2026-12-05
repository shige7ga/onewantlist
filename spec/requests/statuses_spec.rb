require "rails_helper"

RSpec.describe "Statuses", type: :request do
  describe "GET /status" do
    context "ゲストユーザーの場合" do
      it "ステータス詳細ページを表示できる" do
        get status_path

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("マイステータス")
        expect(response.body).to include("ログインの記録")
        expect(response.body).to include("アクションの記録")
      end
    end

    context "ログインユーザーの場合" do
      let(:user) { create(:user) }
      let!(:user_status) { create(:user_status, owner: user) }

      before do
        sign_in user
      end

      it "ステータス詳細ページを表示できる" do
        get status_path

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("マイステータス")
      end
    end

    context "検証用ユーザーの場合" do
      let(:user) { create(:user, :tester) }
      let!(:user_status) { create(:user_status, owner: user) }

      before do
        sign_in user
      end

      it "アカウント編集へのリンクが表示されない" do
        get status_path

        expect(response).to have_http_status(:ok)

        document = response.parsed_body

        expect(
          document.at_css(
            "#hamburger-menu a[href='#{edit_user_registration_path}']"
          )
        ).to be_nil

        expect(
          document.at_css(
            "a[aria-label='ユーザー情報を編集']"
          )
        ).to be_nil
      end
    end

    %i[general admin].each do |role|
      context "#{role}ユーザーの場合" do
        let(:user) { create(:user, role: role) }
        let!(:user_status) { create(:user_status, owner: user) }

        before do
          sign_in user
        end

        it "アカウント編集へのリンクが表示される" do
          get status_path

          expect(response).to have_http_status(:ok)

          document = response.parsed_body

          expect(
            document.at_css(
              "#hamburger-menu a[href='#{edit_user_registration_path}']"
            )
          ).to be_present

          expect(
            document.at_css(
              "a[aria-label='ユーザー情報を編集']"
            )
          ).to be_present
        end
      end
    end
  end
end
