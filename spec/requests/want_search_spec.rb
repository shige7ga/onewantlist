
require "rails_helper"

RSpec.describe "Wantの絞り込み検索", type: :request do
  describe "GET /mypage" do
    let(:user) { create(:user) }
    let!(:user_status) { create(:user_status, owner: user) }

    let(:day_10) { Date.current + 10.days }
    let(:day_20) { Date.current + 20.days }
    let(:day_30) { Date.current + 30.days }

    let!(:early_want) do
      create(:want, owner: user,
             content: "散歩する",
             status: :not_started,
             due_date: day_10)
    end

    let!(:middle_want) do
      create(:want, owner: user,
             content: "読書する",
             status: :in_progress,
             due_date: day_20)
    end

    let!(:late_want) do
      create(:want, owner: user,
             content: "映画を見る",
             status: :completed,
             due_date: day_30)
    end

    let!(:undated_want) do
      create(:want, owner: user,
             content: "期限なしの活動",
             status: :not_started)
    end

    let!(:other_want) do
      other_user = create(:user, email: "other-filter@example.com")

      create(:want, owner: other_user,
             content: "他人の記録",
             status: :completed,
             due_date: day_20)
    end

    before { sign_in user }

    context "検索条件を指定しない場合" do
      it "自分のWantをすべて表示し、検索結果件数は表示しない" do
        get mypage_path

        expect(response).to have_http_status(:ok)

        expect(response.body).to include(
          "散歩する", "読書する", "映画を見る", "期限なしの活動"
        )
        expect(response.body).not_to include("他人の記録")
        expect(response.body).not_to include("検索結果：")
      end
    end

    context "ステータス検索" do
      it "指定したステータスのWantだけ表示する" do
        get mypage_path, params: {
          q: { status_eq: Want.statuses[:completed] }
        }

        expect(response.body).to include("映画を見る")
        expect(response.body).not_to include(
          "散歩する", "読書する", "期限なしの活動",
          "他人の記録"
        )
        expect(response.body).to include("検索結果：1件")
      end

      it "検索後もステータスの選択状態を保持する" do
        get mypage_path, params: {
          q: { status_eq: Want.statuses[:completed] }
        }

        %w[desktop mobile].each do |device|
          option = response.parsed_body.at_css(
            "##{device}-want-search-status option[selected]"
          )

          expect(option["value"])
            .to eq(Want.statuses[:completed].to_s)
        end
      end
    end

    context "期限検索" do
      it "開始日と終了日を含む範囲のWantを表示する" do
        get mypage_path, params: {
          q: {
            due_date_gteq: day_10.iso8601,
            due_date_lteq: day_20.iso8601
          }
        }

        expect(response.body).to include("散歩する", "読書する")
        expect(response.body).not_to include(
          "映画を見る", "期限なしの活動", "他人の記録"
        )
        expect(response.body).to include("検索結果：2件")
      end

      it "開始日のみでも検索できる" do
        get mypage_path, params: {
          q: { due_date_gteq: day_20.iso8601 }
        }

        expect(response.body).to include("読書する", "映画を見る")
        expect(response.body).not_to include(
          "散歩する", "期限なしの活動"
        )
      end

      it "終了日のみでも検索できる" do
        get mypage_path, params: {
          q: { due_date_lteq: day_10.iso8601 }
        }

        expect(response.body).to include("散歩する")
        expect(response.body).not_to include(
          "読書する", "映画を見る", "期限なしの活動"
        )
      end

      it "開始日と終了日が同じでも検索できる" do
        get mypage_path, params: {
          q: {
            due_date_gteq: day_20.iso8601,
            due_date_lteq: day_20.iso8601
          }
        }

        expect(response.body).to include("読書する")
        expect(response.body).not_to include("検索条件にエラーがあります")
      end

      it "過去の期限も検索できる" do
        expired = create(:want, owner: user,
                         content: "期限切れの活動",
                         due_date: day_10)

        # 期限切れデータを再現するため、更新時の検証を回避
        expired.update_column(:due_date, Date.current - 5.days)

        get mypage_path, params: {
          q: { due_date_lteq: Date.yesterday.iso8601 }
        }

        expect(response.body).to include("期限切れの活動")
        expect(response.body).to include("検索結果：1件")
      end
    end

    context "複合検索" do
      it "ステータスと期限の両方に一致するWantだけ表示する" do
        get mypage_path, params: {
          q: {
            status_eq: Want.statuses[:in_progress],
            due_date_gteq: day_20.iso8601,
            due_date_lteq: day_30.iso8601
          }
        }

        expect(response.body).to include("読書する")
        expect(response.body).not_to include(
          "散歩する", "映画を見る", "期限なしの活動"
        )
        expect(response.body).to include("検索結果：1件")
      end
    end

    context "検索結果が0件の場合" do
      it "エラーではなく検索結果0件として表示する" do
        get mypage_path, params: {
          q: {
            status_eq: Want.statuses[:completed],
            due_date_lteq: day_10.iso8601
          }
        }

        expect(response.body).to include("検索結果はありません")
        expect(response.body).to include("検索結果：0件")
        expect(response.body).not_to include(
          "検索条件にエラーがあります", "映画を見る"
        )
      end
    end

    context "バリデーションエラー" do
      it "開始日が終了日より後なら検索せず、入力値を保持する" do
        get mypage_path, params: {
          q: {
            due_date_gteq: day_30.iso8601,
            due_date_lteq: day_10.iso8601
          }
        }

        expect(response).to have_http_status(:ok)
        expect(response.body).to include(
          "終了日は開始日以降に設定してください",
          "検索は実行されていません"
        )

        expect(response.body).not_to include(
          "散歩する", "読書する", "映画を見る",
          "検索結果はありません", "検索結果：0件"
        )

        document = response.parsed_body

        # 入力値が維持されていること
        expect(
          document.at_css("#desktop-want-search-from")["value"]
        ).to eq(day_30.iso8601)

        expect(
          document.at_css("#desktop-want-search-to")["value"]
        ).to eq(day_10.iso8601)

        # モバイル用フォームが開いていること
        expect(
          document.at_css("details.group").has_attribute?("open")
        ).to be true
      end

      it "存在しない日付はエラーにする" do
        get mypage_path, params: {
          q: { due_date_gteq: "2026-02-30" }
        }

        expect(response.body).to include(
          "開始日に正しい日付を指定してください",
          "検索は実行されていません"
        )
      end

      it "不正なステータスはエラーにする" do
        get mypage_path, params: {
          q: { status_eq: "999" }
        }

        expect(response.body).to include(
          "ステータスの指定が不正です",
          "検索は実行されていません"
        )
        expect(response.body).not_to include("検索結果：0件")
      end
    end

    context "ページネーション" do
      it "2ページ目でも検索条件と総件数を維持する" do
        11.times do |i|
          create(:want, owner: user,
                 content: "追加した活動#{i}",
                 status: :completed)
        end

        get mypage_path, params: {
          q: { status_eq: Want.statuses[:completed] }
        }

        # Kaminariが生成した2ページ目へのリンクを取得
        page_2_link = response.parsed_body.css("a[href]").find do |a|
          uri = URI.parse(a["href"])
          query = Rack::Utils.parse_nested_query(uri.query.to_s)
          query["page"] == "2"
        end

        expect(page_2_link).not_to be_nil

        href = page_2_link["href"]
        query = Rack::Utils.parse_nested_query(URI.parse(href).query)

        expect(query.dig("q", "status_eq"))
          .to eq(Want.statuses[:completed].to_s)

        get href

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("検索結果：12件")
      end
    end
  end
end
