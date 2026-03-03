# frozen_string_literal: true

class WeekAnchorPolicy < ApplicationPolicy
  def destroy? = record.user_id == user.id

  class Scope < ApplicationPolicy::Scope
    def resolve = scope.where(user: user)
  end
end
