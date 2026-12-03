# frozen_string_literal: true

module Football
  class NilNilPredictor
    MatchData = Data.define(:match, :display_value)
    class << self
      def call(football_matches, threshold, thresh_value)
        # result_summaries = Hash.new(0)
        team_to_score_list = football_matches.reduce({}) do |h, fm|
          h.tap do |hash|
            hash[fm.hometeam.id] ||= []
            hash[fm.hometeam.id] << fm
            hash[fm.awayteam.id] ||= []
            hash[fm.awayteam.id] << fm
          end
        end
        team_id_to_match_id_to_totals = team_to_score_list.transform_values do |match_list|
          #  key match_id, value sum of scores in previous N matches
          match_list.each_cons(threshold + 1)
                    .filter_map { |l|
                      tail = l[0..-2]
                      [l.last.id, tail.sum(0) { |r| r.result.homescore + r.result.awayscore }] if tail.all? { |match| match.result.present? }
                    }.to_h
        end
        interesting_matches = football_matches.select do |match|
          home_total = team_id_to_match_id_to_totals.fetch(match.hometeam.id)[match.id]
          away_total = team_id_to_match_id_to_totals.fetch(match.awayteam.id)[match.id]

          home_total.present? && away_total.present? && home_total + away_total <= thresh_value
        end
        interesting_matches.select { |m| m.result.present? || m.kickofftime > Time.zone.now }.map do |match|
          home_total = team_id_to_match_id_to_totals.fetch(match.hometeam.id).fetch(match.id)
          away_total = team_id_to_match_id_to_totals.fetch(match.awayteam.id).fetch(match.id)
          total_goals = home_total + away_total
          display_value = if match.result.present?
                            thresh_value - total_goals
                          else
                            total_goals - thresh_value
                          end
          #   if current_season
          #     if result
          #       display_value = thresh_value - total_goals
          #       @leftarray << view_context.match_display(match, display_value)
          #       result_summaries[[result.homescore, result.awayscore]] += 1
          #
          #       @results << [match, display_value]
          #     elsif match.kickofftime > Time.zone.now
          #       display_value = total_goals - thresh_value
          #       if display_value < 8
          #         @rightarray << view_context.fixture_display(match, display_value)
          #         @fixtures << [match, display_value]
          #       end
          #     end
          #   else
          #     display_value = thresh_value - total_goals
          #     if match.kickofftime.month <= 6
          #       @rightarray << view_context.match_display(match, display_value)
          #     else
          #       @leftarray << view_context.match_display(match, display_value)
          #     end
          #     @results << [match, display_value]
          #     @result_summaries[[result.homescore, result.awayscore]] += 1
          #   end
          MatchData.new(match: match, display_value: display_value)
        end
        # @nilnil = @result_summaries[[0, 0]]
        # @onenil = @result_summaries[[1, 0]]
        # @nilone = @result_summaries[[0, 1]]
      end
    end
  end
end
