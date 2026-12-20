require "rails_helper"

RSpec.describe Want, type: :model do
  describe "バリデーション" do
    context "contentについて" do
      it "やりたいことが登録されていれば、有効" do
        want = build(:want)
        expect(want).to be_valid
      end

      include_examples "contentの共通バリデーション", :want
    end

    context "status(enum)について" do
      it "デフォルトでnot_startedになっている" do
        want = build(:want)
        expect(want.status).to eq("not_started")
      end

      it "定義されたstatusを設定できる" do
        want = build(:want, status: :in_progress)
        expect(want.status).to eq("in_progress")
      end

      it "不正なstatusを設定するとエラーになる" do
        want = build(:want, status: :invalid_status)
        expect(want).to be_invalid
      end

      it "statusがnilの場合に無効" do
        want = build(:want, status: nil)
        expect(want).to be_invalid
      end
    end


    context "due_dateについて" do
      it "nilを許容する" do
        want = build(:want, due_date: nil)
        expect(want).to be_valid
      end

      it "空文字を許容する" do
        want = build(:want, due_date: "")
        expect(want).to be_valid
      end

      it "正しい日付文字列は有効" do
        want = build(:want, due_date: "2026-12-25")
        expect(want).to be_valid
      end

      it "日付以外の文字列は無効" do
        want = build(:want, due_date: "abc")

        expect(want).to be_invalid
        expect(want.errors[:due_date])
          .to include("は正しい日付を指定してください")
      end

      it "存在しない日付は無効" do
        want = build(:want, due_date: "2026-02-30")

        expect(want).to be_invalid
        expect(want.errors[:due_date])
          .to include("は正しい日付を指定してください")
      end

      it "YYYY-MM-DD以外の形式は無効" do
        want = build(:want, due_date: "2026/12/25")

        expect(want).to be_invalid
      end

      it "日付オブジェクトは有効" do
        want = build(:want, due_date: Date.new(2026, 12, 25))
        expect(want).to be_valid
      end

      it "不正な日付を設定した後でも、正常な日付に修正できる" do
        want = build(:want, due_date: "abc")
        expect(want).to be_invalid
        want.due_date = "2026-12-25"
        expect(want).to be_valid
      end
    end
  end
end
