require "rails_helper"

RSpec.describe UserPolicy do
  let(:general) { build(:user) }
  let(:admin) { build(:user, :admin) }
  let(:tester) { build(:user, :tester) }
  let(:other_user) { build(:user, email: "other@example.com") }

  %i[edit? update? destroy?].each do |action|
    describe "##{action}" do
      it "一般ユーザーは自分自身の操作ができる" do
        policy = described_class.new(general, general)

        expect(policy.public_send(action)).to be true
      end

      it "管理者は自分自身の操作ができる" do
        policy = described_class.new(admin, admin)

        expect(policy.public_send(action)).to be true
      end

      it "検証用ユーザーは自分自身の操作ができない" do
        policy = described_class.new(tester, tester)

        expect(policy.public_send(action)).to be false
      end

      it "一般ユーザーは他人のアカウントを操作できない" do
        policy = described_class.new(general, other_user)

        expect(policy.public_send(action)).to be false
      end

      it "管理者も他人のアカウントを操作できない" do
        policy = described_class.new(admin, other_user)

        expect(policy.public_send(action)).to be false
      end

      it "未ログインユーザーは操作できない" do
        policy = described_class.new(nil, general)

        expect(policy.public_send(action)).to be false
      end
    end
  end
end
