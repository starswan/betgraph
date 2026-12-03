# frozen_string_literal: true

require "rails_helper"

module Football
  RSpec.describe NilNilPredictor do
    context "with simple matches" do
      let(:leeds) { build_stubbed(:team) }
      let(:westham) { build_stubbed(:team) }
      let(:burnley) { build_stubbed(:team) }
      let(:brighton) { build_stubbed(:team) }
      let(:football_matches) do
        [
          build_stubbed(:soccer_match, name: "m1",
                                       venue: leeds,
                                       teams: [leeds, westham], result: build(:result, homescore: 1, awayscore: 0)),
          build_stubbed(:soccer_match, name: "m2",
                                       venue: burnley,
                                       teams: [burnley, brighton], result: build(:result, homescore: 0, awayscore: 1)),
          build_stubbed(:soccer_match, name: "m3",
                                       venue: leeds,
                                       teams: [leeds, brighton], result: build(:result, homescore: 0, awayscore: 0)),
          build_stubbed(:soccer_match, name: "m4",
                                       venue: westham,
                                       teams: [westham, burnley], result: build(:result, homescore: 0, awayscore: 0)),
          build_stubbed(:soccer_match, name: "m5",
                                       venue: leeds,
                                       teams: [leeds, burnley], result: build(:result, homescore: 1, awayscore: 0)),
          build_stubbed(:soccer_match, name: "m6",
                                       venue: westham,
                                       teams: [westham, brighton], result: build(:result, homescore: 0, awayscore: 1)),
        ]
      end

      it "returns the values" do
        expect(described_class.call(football_matches, 1, 2)
                              .map { |md| [md.match.name, md.display_value] }.to_h)
          .to eq({ "m3" => 0, "m4" => 0, "m5" => 2, "m6" => 2 })
      end
    end
  end
end
