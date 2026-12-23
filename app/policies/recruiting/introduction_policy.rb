class Recruiting::IntroductionPolicy < Recruiting::BasePolicy
  relation_scope { |introductions| company ? introductions.in_cabinet.where(company:) : introductions.none }
end
