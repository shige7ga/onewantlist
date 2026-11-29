require "rails_helper"

RSpec.describe Admin::UserPolicy do
  let(:admin) { build(:user, :admin) }
  let(:general) { build(:user) }
  let(:tester) { build(:user, :tester) }

  describe "#index?" do
    it "管理者は一覧を表示できる" do
      policy = described_class.new(admin, User)

      expect(policy.index?).to be true
    end

    it "一般ユーザーは一覧を表示できない" do
      policy = described_class.new(general, User)

      expect(policy.index?).to be false
    end

    it "検証用ユーザーは一覧を表示できない" do
      policy = described_class.new(tester, User)

      expect(policy.index?).to be false
    end
  end

  describe "#update_role?" do
    it "管理者は一般ユーザーのロールを変更できる" do
      policy = described_class.new(admin, general)

      expect(policy.update_role?).to be true
    end

    it "管理者は検証用ユーザーのロールを変更できる" do
      policy = described_class.new(admin, tester)

      expect(policy.update_role?).to be true
    end

    it "管理者のロールは変更できない" do
      policy = described_class.new(admin, admin)

      expect(policy.update_role?).to be false
    end

    it "一般ユーザーはロールを変更できない" do
      policy = described_class.new(general, tester)

      expect(policy.update_role?).to be false
    end

    it "検証用ユーザーはロールを変更できない" do
      policy = described_class.new(tester, general)

      expect(policy.update_role?).to be false
    end
  end
end
