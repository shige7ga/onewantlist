require "rails_helper"

RSpec.describe Gacha::Draw do
  let(:owner) { create(:user) }
  let!(:user_status) { create(:user_status, owner: owner) }
  let!(:random_want) { create(:random_want) }

  subject(:result) do
    described_class.new(owner: owner).call
  end

  describe "#call" do
    it "ガチャを抽選して1日の利用回数を増やす" do
      expect(result.success?).to be true
      expect(result.random_want).to eq(random_want)
      expect(user_status.reload.random_gacha_count).to eq(1)
    end

    it "日付が変わったら利用回数を初期化する" do
      user_status.update!(
        random_gacha_date: Date.yesterday,
        random_gacha_count: 5
      )

      result

      expect(user_status.reload).to have_attributes(
        random_gacha_date: Date.current,
        random_gacha_count: 1
      )
    end

    it "10回目の抽選で日次アクションのEXPを付与する" do
      user_status.update!(
        random_gacha_date: Date.current,
        random_gacha_count: 9,
        last_action_date: Date.yesterday
      )

      expect(result.events).to include(
        hash_including(
          type: "exp_up",
          source: "daily_action"
        )
      )

      expect(user_status.reload.random_gacha_count).to eq(10)
    end

    it "10回利用済みの場合は抽選しない" do
      user_status.update!(
        random_gacha_date: Date.current,
        random_gacha_count: 10
      )

      expect(result.error).to eq(:daily_limit)
      expect(result.random_want).to be_nil
      expect(result.events).to eq([])
      expect(user_status.reload.random_gacha_count).to eq(10)
    end

    it "本日登録済みの場合は抽選しない" do
      user_status.update!(
        last_want_registration_date: Date.current
      )

      expect(result.error).to eq(:already_registered)
    end

    it "EXP更新に失敗したらガチャ回数も元に戻す" do
      user_status.update!(
        random_gacha_date: Date.current,
        random_gacha_count: 9,
        last_action_date: Date.yesterday
      )

      allow(Experience::Grant).to receive(:new)
        .and_raise(StandardError, "EXP付与失敗")

      expect { result }.to raise_error(StandardError, "EXP付与失敗")

      expect(user_status.reload.random_gacha_count).to eq(9)
    end

    it "ガチャ候補が存在しない場合は回数を増やさない" do
      random_want.destroy!

      expect(result.error).to eq(:no_random_want)
      expect(result.random_want).to be_nil
      expect(user_status.reload.random_gacha_count).to eq(0)
    end

    context "検証用ユーザーの場合" do
      let(:owner) { create(:user, :tester) }

      it "11回目のガチャを引ける" do
        user_status.update!(
          random_gacha_date: Date.current,
          random_gacha_count: 10
        )

        expect(result.success?).to be true

        expect(
          user_status.reload.random_gacha_count
        ).to eq(11)
      end

      it "本日登録済みでもガチャを引ける" do
        user_status.update!(
          last_want_registration_date: Date.current
        )

        expect(result.success?).to be true
      end

      it "11回目には追加の経験値を付与しない" do
        user_status.update!(
          random_gacha_date: Date.current,
          random_gacha_count: 10,
          last_action_date: Date.current
        )

        before_experience = user_status.experience

        expect(result.success?).to be true
        expect(result.events).to eq([])
        expect(user_status.reload.experience).to eq(before_experience)
      end

      it "10回ごとにEXPを獲得し、それ以外では増えない" do
        draw = described_class.new(owner: owner)
        events_by_count = {}

        30.times do |i|
          draw_result = draw.call

          expect(draw_result.success?).to be true
          events_by_count[i + 1] = draw_result.events
        end

        expect(user_status.reload).to have_attributes(
          random_gacha_count: 30,
          experience: 30,
          action_count: 1
        )

        # 10・20・30回目にはEXPイベントが発生する
        [ 10, 20, 30 ].each do |count|
          expect(events_by_count[count]).to include(
            hash_including(
              type: "exp_up",
              source: "daily_action",
              exp: 10
            )
          )
        end

        # それ以外の回数ではEXPイベントが発生しない
        [ 1, 9, 11, 19, 21, 29 ].each do |count|
          expect(events_by_count[count]).to eq([])
        end
      end

      it "本日アクション済みでも20回目のガチャでEXPを獲得する" do
        user_status.update!(
          random_gacha_date: Date.current,
          random_gacha_count: 19,
          last_action_date: Date.current,
          last_want_registration_date: Date.current,
          action_count: 1,
          action_streak: 1,
          longest_action_streak: 1
        )

        expect {
          result
        }.to change {
          user_status.reload.experience
        }.by(10)

        expect(user_status.random_gacha_count).to eq(20)
        expect(user_status.action_count).to eq(1)
      end

      it "10回目のガチャでレベルアップイベントを返す" do
        user_status.update!(
          random_gacha_date: Date.current,
          random_gacha_count: 9,
          last_action_date: Date.yesterday
        )

        expect(result.events).to include(
          hash_including(
            type: "exp_up",
            source: "daily_action",
            exp: 10
          ),
          hash_including(
            type: "lv_up",
            source: "daily_action",
            level: 2
          )
        )

        expect(user_status.reload.level).to eq(2)
      end
    end
  end
end
