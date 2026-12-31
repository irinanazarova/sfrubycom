# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.2].define(version: 2026_12_30_180000) do
  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "api_tokens", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "name", null: false
    t.string "token_digest", null: false
    t.datetime "last_used_at"
    t.datetime "revoked_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["token_digest"], name: "index_api_tokens_on_token_digest", unique: true
    t.index ["user_id"], name: "index_api_tokens_on_user_id"
  end

  create_table "blog_subscriptions", force: :cascade do |t|
    t.string "email", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_blog_subscriptions_on_email", unique: true
  end

  create_table "bot_runs", force: :cascade do |t|
    t.string "bot", null: false
    t.string "status", null: false
    t.text "comment"
    t.text "error"
    t.datetime "finished_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_bot_runs_on_created_at"
  end

  create_table "check_ins", force: :cascade do |t|
    t.string "gathering_type", null: false
    t.integer "gathering_id", null: false
    t.string "email_digest", null: false
    t.datetime "checked_in_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email_digest"], name: "index_check_ins_on_email_digest"
    t.index ["gathering_type", "gathering_id", "email_digest"], name: "index_check_ins_on_gathering_and_email_digest", unique: true
  end

  create_table "cloud_cards", force: :cascade do |t|
    t.integer "team_id", null: false
    t.string "person_name", null: false
    t.string "url", null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["team_id", "url"], name: "index_cloud_cards_on_team_id_and_url", unique: true
  end

  create_table "companies", force: :cascade do |t|
    t.string "slug", null: false
    t.string "name", null: false
    t.string "url"
    t.boolean "ruby_product", default: false, null: false
    t.boolean "yc", default: false, null: false
    t.text "description"
    t.integer "founded_year"
    t.string "funding_stage"
    t.string "funding"
    t.string "funding_url"
    t.bigint "valuation_usd"
    t.string "valuation_url"
    t.string "news"
    t.string "news_url"
    t.string "industry"
    t.string "growth_stage"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "startups_on_rails_interview", default: false, null: false
    t.string "logo_shape"
    t.index ["slug"], name: "index_companies_on_slug", unique: true
    t.check_constraint "funding_stage IN ('pre_seed', 'seed', 'series_a', 'series_b', 'series_c_plus', 'bootstrapped', 'public', 'acquired', 'pe_owned')", name: "companies_funding_stage"
    t.check_constraint "growth_stage IN ('seed', 'early', 'growth', 'large')", name: "companies_growth_stage"
    t.check_constraint "logo_shape IN ('wide', 'tall')", name: "companies_logo_shape"
  end

  create_table "company_aliases", force: :cascade do |t|
    t.integer "company_id", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_company_aliases_on_company_id"
    t.index ["name"], name: "index_company_aliases_on_name", unique: true
  end

  create_table "company_domains", force: :cascade do |t|
    t.integer "company_id", null: false
    t.string "domain", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_company_domains_on_company_id"
    t.index ["domain"], name: "index_company_domains_on_domain", unique: true
  end

  create_table "conference_crew_members", force: :cascade do |t|
    t.integer "conference_id", null: false
    t.integer "person_id", null: false
    t.string "role", null: false
    t.string "cloud_card_url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["conference_id", "person_id"], name: "index_conference_crew_members_on_conference_id_and_person_id", unique: true
    t.index ["conference_id"], name: "index_conference_crew_members_on_conference_id"
    t.index ["person_id"], name: "index_conference_crew_members_on_person_id"
    t.check_constraint "role IN ('organizer', 'volunteer')", name: "conference_crew_members_role"
  end

  create_table "conference_days", force: :cascade do |t|
    t.integer "conference_id", null: false
    t.date "date", null: false
    t.string "theme"
    t.text "tagline"
    t.json "links", default: [], null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["conference_id", "date"], name: "index_conference_days_on_conference_id_and_date", unique: true
    t.index ["conference_id"], name: "index_conference_days_on_conference_id"
  end

  create_table "conference_teams", force: :cascade do |t|
    t.integer "conference_id", null: false
    t.integer "company_id", null: false
    t.integer "attendees_count", null: false
    t.integer "cloud_cards_count", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_conference_teams_on_company_id"
    t.index ["conference_id", "company_id"], name: "index_conference_teams_on_conference_id_and_company_id", unique: true
    t.index ["conference_id"], name: "index_conference_teams_on_conference_id"
    t.check_constraint "attendees_count >= 2", name: "conference_teams_two_or_more_attendees"
  end

  create_table "conferences", force: :cascade do |t|
    t.integer "year", null: false
    t.string "name", null: false
    t.date "starts_on", null: false
    t.date "ends_on", null: false
    t.string "time_zone", default: "America/Los_Angeles", null: false
    t.string "venue", null: false
    t.string "luma_url", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "luma_id"
    t.datetime "check_ins_attempted_at"
    t.datetime "check_ins_imported_at"
    t.index ["luma_id"], name: "index_conferences_on_luma_id", unique: true
    t.index ["year"], name: "index_conferences_on_year", unique: true
  end

  create_table "conversation_groups", force: :cascade do |t|
    t.integer "schedule_block_id", null: false
    t.string "audience", null: false
    t.string "title", null: false
    t.json "host_names", default: [], null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["schedule_block_id"], name: "index_conversation_groups_on_schedule_block_id", unique: true
    t.check_constraint "audience IN ('everyone', 'small_teams', 'big_teams')", name: "conversation_groups_audience"
  end

  create_table "events", force: :cascade do |t|
    t.string "luma_id", null: false
    t.string "luma_url", null: false
    t.string "name", null: false
    t.datetime "starts_at", null: false
    t.datetime "ends_at", null: false
    t.string "time_zone", null: false
    t.string "venue"
    t.string "address"
    t.string "cover_url"
    t.boolean "registration_open", default: false, null: false
    t.integer "spots_remaining"
    t.string "kind", null: false
    t.integer "host_company_id"
    t.integer "conference_id"
    t.boolean "featured", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "check_ins_attempted_at"
    t.datetime "check_ins_imported_at"
    t.index ["conference_id"], name: "index_events_on_conference_id"
    t.index ["host_company_id"], name: "index_events_on_host_company_id"
    t.index ["luma_id"], name: "index_events_on_luma_id", unique: true
    t.index ["luma_url"], name: "index_events_on_luma_url", unique: true
    t.check_constraint "ends_at >= starts_at", name: "events_ends_after_start"
    t.check_constraint "kind IN ('meetup', 'workshop', 'hackathon', 'social', 'community')", name: "events_kind"
  end

  create_table "feedback_themes", force: :cascade do |t|
    t.string "title", null: false
    t.string "status", default: "reported", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["title"], name: "index_feedback_themes_on_title", unique: true
  end

  create_table "feedbacks", force: :cascade do |t|
    t.integer "user_id"
    t.integer "theme_id"
    t.string "audience", null: false
    t.string "kind", null: false
    t.string "question"
    t.text "message", null: false
    t.string "page"
    t.datetime "read_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["theme_id"], name: "index_feedbacks_on_theme_id"
    t.index ["user_id"], name: "index_feedbacks_on_user_id"
  end

  create_table "host_profiles", force: :cascade do |t|
    t.integer "company_id", null: false
    t.string "summary", null: false
    t.string "ruby_connection"
    t.string "tag"
    t.string "founders"
    t.string "leadership"
    t.text "product"
    t.text "history"
    t.text "ruby_ecosystem"
    t.string "ruby_source_url"
    t.string "ruby_source_label"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_host_profiles_on_company_id", unique: true
  end

  create_table "hostings", force: :cascade do |t|
    t.string "gathering_type", null: false
    t.integer "gathering_id", null: false
    t.string "email_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email_digest"], name: "index_hostings_on_email_digest"
    t.index ["gathering_type", "gathering_id", "email_digest"], name: "index_hostings_on_gathering_and_email_digest", unique: true
  end

  create_table "impersonations", force: :cascade do |t|
    t.integer "user_id"
    t.integer "organizer_id"
    t.string "organizer_name", null: false
    t.datetime "ended_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["organizer_id"], name: "index_impersonations_on_organizer_id"
    t.index ["user_id"], name: "index_impersonations_on_user_id"
  end

  create_table "introduction_stage_changes", force: :cascade do |t|
    t.integer "introduction_id", null: false
    t.integer "user_id"
    t.string "stage", null: false
    t.datetime "created_at", null: false
    t.index ["introduction_id"], name: "index_introduction_stage_changes_on_introduction_id"
    t.index ["user_id"], name: "index_introduction_stage_changes_on_user_id"
  end

  create_table "introductions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "company_id", null: false
    t.integer "job_id"
    t.string "job_title", null: false
    t.text "note", null: false
    t.string "contact_email", null: false
    t.boolean "shares_attendance", default: false, null: false
    t.string "status", default: "requested", null: false
    t.string "company_contact_email"
    t.datetime "passed_on_at"
    t.datetime "declined_at"
    t.datetime "withdrawn_at"
    t.datetime "outcome_requested_at"
    t.string "reported_outcome"
    t.datetime "outcome_reported_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "stage", default: "to_review", null: false
    t.text "company_note"
    t.index ["company_id"], name: "index_introductions_on_company_id"
    t.index ["job_id"], name: "index_introductions_on_job_id"
    t.index ["status"], name: "index_introductions_on_status"
    t.index ["user_id", "job_id"], name: "index_introductions_on_open_user_and_job", unique: true, where: "status IN ('requested', 'passed_on')"
  end

  create_table "invitations", force: :cascade do |t|
    t.string "code", null: false
    t.string "name", null: false
    t.string "audience", default: "engineer", null: false
    t.string "github_login", collation: "NOCASE"
    t.integer "person_id"
    t.integer "user_id"
    t.datetime "expires_at", null: false
    t.datetime "accepted_at"
    t.datetime "revoked_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "company_id"
    t.index ["code"], name: "index_invitations_on_code", unique: true
    t.index ["company_id"], name: "index_invitations_on_company_id"
    t.index ["person_id"], name: "index_invitations_on_person_id"
    t.index ["user_id"], name: "index_invitations_on_user_id"
    t.check_constraint "person_id IS NULL OR github_login IS NOT NULL", name: "invitations_person_with_github_login"
  end

  create_table "job_alerts", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "board_query", null: false
    t.datetime "covered_until", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "board_query"], name: "index_job_alerts_on_user_id_and_board_query", unique: true
  end

  create_table "job_boards", force: :cascade do |t|
    t.string "kind", null: false
    t.string "org", null: false
    t.integer "company_id"
    t.text "evidence"
    t.datetime "scanned_at"
    t.datetime "failed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_job_boards_on_company_id"
    t.index ["kind", "org"], name: "index_job_boards_on_kind_and_org", unique: true
  end

  create_table "job_marks", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "job_id", null: false
    t.string "kind", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["job_id"], name: "index_job_marks_on_job_id"
    t.index ["user_id", "job_id", "kind"], name: "index_job_marks_on_user_id_and_job_id_and_kind", unique: true
  end

  create_table "jobs", force: :cascade do |t|
    t.integer "company_id"
    t.string "slug", null: false
    t.string "title"
    t.string "location"
    t.string "employment_type"
    t.string "salary"
    t.text "description"
    t.json "chips", default: [], null: false
    t.string "url", null: false
    t.date "posted_on"
    t.boolean "entry_level"
    t.boolean "featured", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "status", default: "pending_review", null: false
    t.text "hold_reason"
    t.datetime "archived_at"
    t.text "archive_reason"
    t.integer "replaced_by_id"
    t.string "board_posting_id"
    t.datetime "gone_from_board_at"
    t.string "suggested_decision"
    t.text "suggested_reason"
    t.datetime "review_attempted_at"
    t.string "tracking_query"
    t.datetime "live_at"
    t.string "ruby_requirement"
    t.index ["board_posting_id"], name: "index_jobs_on_board_posting_id"
    t.index ["company_id"], name: "index_jobs_on_company_id"
    t.index ["live_at"], name: "index_jobs_on_live_at"
    t.index ["replaced_by_id"], name: "index_jobs_on_replaced_by_id"
    t.index ["slug"], name: "index_jobs_on_slug", unique: true
    t.index ["status"], name: "index_jobs_on_status"
    t.index ["url"], name: "index_jobs_on_url"
  end

  create_table "news_item_reactions", force: :cascade do |t|
    t.integer "news_item_id", null: false
    t.string "title", null: false
    t.string "author", null: false
    t.string "url", null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["news_item_id"], name: "index_news_item_reactions_on_news_item_id"
  end

  create_table "news_items", force: :cascade do |t|
    t.string "slug", null: false
    t.date "published_on", null: false
    t.string "headline", null: false
    t.text "summary", null: false
    t.string "url", null: false
    t.string "category", null: false
    t.string "source"
    t.integer "company_id"
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_news_items_on_company_id"
    t.index ["published_on", "position"], name: "index_news_items_on_published_on_and_position"
    t.index ["slug"], name: "index_news_items_on_slug", unique: true
  end

  create_table "open_source_projects", force: :cascade do |t|
    t.integer "company_id", null: false
    t.string "name", null: false
    t.string "url", null: false
    t.string "description"
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id", "name"], name: "index_open_source_projects_on_company_id_and_name", unique: true
    t.index ["company_id"], name: "index_open_source_projects_on_company_id"
  end

  create_table "people", force: :cascade do |t|
    t.string "slug", null: false
    t.string "name", null: false
    t.json "socials", default: [], null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.index ["slug"], name: "index_people_on_slug", unique: true
    t.index ["user_id"], name: "index_people_on_user_id"
  end

  create_table "photo_albums", force: :cascade do |t|
    t.string "slug", null: false
    t.string "title", null: false
    t.text "description"
    t.string "author"
    t.integer "conference_id"
    t.integer "event_id"
    t.boolean "featured", default: false, null: false
    t.json "photo_urls", default: [], null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["conference_id"], name: "index_photo_albums_on_conference_id"
    t.index ["event_id"], name: "index_photo_albums_on_event_id"
    t.index ["slug"], name: "index_photo_albums_on_slug", unique: true
  end

  create_table "posts", force: :cascade do |t|
    t.string "slug", null: false
    t.string "title", null: false
    t.text "summary"
    t.text "body", null: false
    t.string "look", default: "article", null: false
    t.datetime "published_at"
    t.integer "author_id", null: false
    t.integer "event_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "emailed_at"
    t.index ["author_id"], name: "index_posts_on_author_id"
    t.index ["event_id"], name: "index_posts_on_event_id"
    t.index ["published_at"], name: "index_posts_on_published_at"
    t.index ["slug"], name: "index_posts_on_slug", unique: true
  end

  create_table "product_events", force: :cascade do |t|
    t.string "name", null: false
    t.string "audience", null: false
    t.integer "user_id"
    t.string "subject_type"
    t.integer "subject_id"
    t.date "occurred_on", null: false
    t.datetime "created_at", null: false
    t.index ["name", "occurred_on"], name: "index_product_events_on_name_and_occurred_on"
    t.index ["subject_type", "subject_id"], name: "index_product_events_on_subject"
    t.index ["user_id", "occurred_on"], name: "index_product_events_on_daily_visit", unique: true, where: "name = 'visit'"
  end

  create_table "proposal_drafts", force: :cascade do |t|
    t.json "content", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_proposal_drafts_on_created_at"
  end

  create_table "proposal_offered_dates", force: :cascade do |t|
    t.integer "proposal_id", null: false
    t.integer "event_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["event_id"], name: "index_proposal_offered_dates_on_event_id"
    t.index ["proposal_id", "event_id"], name: "index_proposal_offered_dates_on_proposal_id_and_event_id", unique: true
  end

  create_table "proposals", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "speaker_name", null: false
    t.string "company_name"
    t.string "title", null: false
    t.text "description", null: false
    t.integer "duration_minutes", null: false
    t.json "links", default: [], null: false
    t.boolean "open_to_later_dates", default: false, null: false
    t.datetime "withdrawn_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_proposals_on_user_id"
    t.check_constraint "duration_minutes IN (10, 20, 30)", name: "proposals_duration_minutes"
  end

  create_table "recruiters", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "company_id", null: false
    t.string "summary_frequency", default: "daily", null: false
    t.datetime "covered_until", null: false
    t.datetime "removed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_recruiters_on_company_id"
    t.index ["user_id"], name: "index_recruiters_on_user_id", unique: true
  end

  create_table "repositories", force: :cascade do |t|
    t.string "full_name", null: false, collation: "NOCASE"
    t.text "description"
    t.string "language"
    t.integer "stars_count", null: false
    t.datetime "synced_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["full_name"], name: "index_repositories_on_full_name", unique: true
  end

  create_table "revisions", force: :cascade do |t|
    t.string "record_type", null: false
    t.integer "record_id", null: false
    t.integer "api_token_id"
    t.string "action", null: false
    t.json "changeset", default: {}, null: false
    t.datetime "created_at", null: false
    t.string "author_name", null: false
    t.integer "user_id"
    t.index ["api_token_id"], name: "index_revisions_on_api_token_id"
    t.index ["record_type", "record_id"], name: "index_revisions_on_record"
    t.index ["user_id"], name: "index_revisions_on_user_id"
  end

  create_table "schedule_block_slots", force: :cascade do |t|
    t.integer "schedule_block_id", null: false
    t.integer "talk_id", null: false
    t.datetime "starts_at", null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["schedule_block_id"], name: "index_schedule_block_slots_on_schedule_block_id"
    t.index ["talk_id"], name: "index_schedule_block_slots_on_talk_id", unique: true
  end

  create_table "schedule_blocks", force: :cascade do |t|
    t.integer "conference_id", null: false
    t.string "kind", null: false
    t.datetime "starts_at", null: false
    t.datetime "ends_at", null: false
    t.string "audience"
    t.string "track"
    t.string "title"
    t.string "location"
    t.text "description"
    t.string "url"
    t.string "host_name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["conference_id", "starts_at"], name: "index_schedule_blocks_on_conference_id_and_starts_at"
    t.index ["conference_id"], name: "index_schedule_blocks_on_conference_id"
    t.check_constraint "audience IN ('everyone', 'small_teams', 'big_teams')", name: "schedule_blocks_audience"
    t.check_constraint "ends_at >= starts_at", name: "schedule_blocks_ends_after_start"
    t.check_constraint "kind IN ('doors', 'welcome', 'break', 'lunch', 'keynote', 'talks', 'event')", name: "schedule_blocks_kind"
    t.check_constraint "track IN ('main', 'blackbox', 'workshop')", name: "schedule_blocks_track"
  end

  create_table "sponsor_packages", force: :cascade do |t|
    t.integer "conference_id", null: false
    t.string "name", null: false
    t.string "emoji"
    t.integer "price_usd"
    t.string "payment_url"
    t.text "summary", null: false
    t.string "badge"
    t.boolean "featured", default: false, null: false
    t.json "benefits", default: [], null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "slots"
    t.integer "slots_claimed", default: 0, null: false
    t.boolean "on_sale", default: true, null: false
    t.string "price_label"
    t.string "contact_label"
    t.index ["conference_id", "name"], name: "index_sponsor_packages_on_conference_id_and_name", unique: true
    t.index ["conference_id"], name: "index_sponsor_packages_on_conference_id"
    t.check_constraint "slots_claimed >= 0", name: "sponsor_packages_slots_claimed_not_negative"
  end

  create_table "sponsor_tiers", force: :cascade do |t|
    t.integer "conference_id", null: false
    t.string "name", null: false
    t.integer "position", default: 0, null: false
    t.boolean "job_board", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "logo_size", default: "md", null: false
    t.string "heading_tone", default: "accent", null: false
    t.boolean "shares_row", default: false, null: false
    t.boolean "organizers", default: false, null: false
    t.index ["conference_id", "name"], name: "index_sponsor_tiers_on_conference_id_and_name", unique: true
    t.index ["conference_id"], name: "index_sponsor_tiers_on_conference_id"
    t.check_constraint "heading_tone IN ('accent', 'community', 'emerald', 'muted')", name: "sponsor_tiers_heading_tone"
    t.check_constraint "logo_size IN ('xl', 'lg', 'md', 'sm', 'xs')", name: "sponsor_tiers_logo_size"
  end

  create_table "sponsorships", force: :cascade do |t|
    t.integer "sponsor_tier_id", null: false
    t.integer "company_id", null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_sponsorships_on_company_id"
    t.index ["sponsor_tier_id", "company_id"], name: "index_sponsorships_on_sponsor_tier_id_and_company_id", unique: true
    t.index ["sponsor_tier_id"], name: "index_sponsorships_on_sponsor_tier_id"
  end

  create_table "talk_speakers", force: :cascade do |t|
    t.integer "talk_id", null: false
    t.integer "person_id", null: false
    t.integer "company_id"
    t.string "role"
    t.text "bio"
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_talk_speakers_on_company_id"
    t.index ["person_id"], name: "index_talk_speakers_on_person_id"
    t.index ["talk_id", "person_id"], name: "index_talk_speakers_on_talk_id_and_person_id", unique: true
    t.index ["talk_id"], name: "index_talk_speakers_on_talk_id"
  end

  create_table "talks", force: :cascade do |t|
    t.string "slug", null: false
    t.string "title", null: false
    t.string "kind", null: false
    t.text "description"
    t.string "cfp_id"
    t.string "cfp_title"
    t.text "cfp_abstract"
    t.integer "conference_id"
    t.integer "event_id"
    t.integer "company_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cfp_id"], name: "index_talks_on_cfp_id", unique: true
    t.index ["company_id"], name: "index_talks_on_company_id"
    t.index ["conference_id"], name: "index_talks_on_conference_id"
    t.index ["event_id"], name: "index_talks_on_event_id"
    t.index ["slug"], name: "index_talks_on_slug", unique: true
    t.check_constraint "conference_id IS NOT NULL OR event_id IS NOT NULL", name: "talks_held_somewhere"
    t.check_constraint "kind IN ('keynote', 'talk', 'lightning', 'workshop', 'panel', 'demo')", name: "talks_kind"
  end

  create_table "ticket_tiers", force: :cascade do |t|
    t.integer "conference_id", null: false
    t.string "name", null: false
    t.integer "price_usd", null: false
    t.date "ends_on"
    t.boolean "on_sale", default: true, null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["conference_id", "name"], name: "index_ticket_tiers_on_conference_id_and_name", unique: true
    t.index ["conference_id"], name: "index_ticket_tiers_on_conference_id"
    t.check_constraint "price_usd > 0", name: "ticket_tiers_price_usd_positive"
  end

  create_table "user_emails", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "email", null: false
    t.datetime "confirmed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_user_emails_on_confirmed_email", unique: true, where: "confirmed_at IS NOT NULL"
    t.index ["user_id", "email"], name: "index_user_emails_on_user_id_and_email", unique: true
  end

  create_table "user_oauth_providers", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "provider", null: false
    t.string "uid", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["provider", "uid"], name: "index_user_oauth_providers_on_provider_and_uid", unique: true
    t.index ["user_id", "provider"], name: "index_user_oauth_providers_on_user_id_and_provider", unique: true
    t.index ["user_id"], name: "index_user_oauth_providers_on_user_id"
  end

  create_table "user_profiles", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "handle", collation: "NOCASE"
    t.string "headline"
    t.string "location"
    t.text "bio"
    t.string "website_url"
    t.string "linkedin_url"
    t.boolean "published", default: false, null: false
    t.boolean "shows_attendance", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["handle"], name: "index_user_profiles_on_handle", unique: true
    t.index ["user_id"], name: "index_user_profiles_on_user_id", unique: true
    t.check_constraint "NOT published OR handle IS NOT NULL", name: "user_profiles_published_with_handle"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "auth_token"
    t.boolean "admin", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "audience", default: "engineer", null: false
    t.datetime "feedback_requested_at"
    t.index ["auth_token"], name: "index_users_on_auth_token", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  create_table "video_chapters", force: :cascade do |t|
    t.integer "video_id", null: false
    t.integer "talk_id", null: false
    t.integer "position", default: 0, null: false
    t.integer "start_second"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "open_mic", default: false, null: false
    t.text "summary"
    t.index ["talk_id"], name: "index_video_chapters_on_talk_id", unique: true
    t.index ["video_id"], name: "index_video_chapters_on_video_id"
    t.check_constraint "start_second >= 0", name: "video_chapters_start_second_not_negative"
  end

  create_table "videos", force: :cascade do |t|
    t.string "youtube_id", null: false
    t.string "title", null: false
    t.integer "event_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.date "recorded_on", null: false
    t.integer "position", default: 0, null: false
    t.integer "conference_id"
    t.string "series"
    t.string "presenter_name"
    t.string "presenter_role"
    t.integer "presenter_company_id"
    t.string "interviewer_name"
    t.text "description"
    t.text "summary"
    t.integer "duration_seconds"
    t.index ["conference_id"], name: "index_videos_on_conference_id"
    t.index ["event_id"], name: "index_videos_on_event_id"
    t.index ["presenter_company_id"], name: "index_videos_on_presenter_company_id"
    t.index ["youtube_id"], name: "index_videos_on_youtube_id", unique: true
    t.check_constraint "duration_seconds > 0", name: "videos_duration_seconds_positive"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "api_tokens", "users"
  add_foreign_key "cloud_cards", "conference_teams", column: "team_id"
  add_foreign_key "company_aliases", "companies"
  add_foreign_key "company_domains", "companies"
  add_foreign_key "conference_crew_members", "conferences"
  add_foreign_key "conference_crew_members", "people"
  add_foreign_key "conference_days", "conferences"
  add_foreign_key "conference_teams", "companies"
  add_foreign_key "conference_teams", "conferences"
  add_foreign_key "conversation_groups", "schedule_blocks"
  add_foreign_key "events", "companies", column: "host_company_id"
  add_foreign_key "events", "conferences"
  add_foreign_key "feedbacks", "feedback_themes", column: "theme_id", on_delete: :nullify
  add_foreign_key "feedbacks", "users", on_delete: :nullify
  add_foreign_key "host_profiles", "companies"
  add_foreign_key "impersonations", "users"
  add_foreign_key "impersonations", "users", column: "organizer_id"
  add_foreign_key "introduction_stage_changes", "introductions", on_delete: :cascade
  add_foreign_key "introduction_stage_changes", "users", on_delete: :nullify
  add_foreign_key "introductions", "companies"
  add_foreign_key "introductions", "jobs", on_delete: :nullify
  add_foreign_key "introductions", "users", on_delete: :cascade
  add_foreign_key "invitations", "companies"
  add_foreign_key "invitations", "people", on_delete: :nullify
  add_foreign_key "invitations", "users", on_delete: :nullify
  add_foreign_key "job_alerts", "users", on_delete: :cascade
  add_foreign_key "job_boards", "companies", on_delete: :nullify
  add_foreign_key "job_marks", "jobs", on_delete: :cascade
  add_foreign_key "job_marks", "users", on_delete: :cascade
  add_foreign_key "jobs", "companies"
  add_foreign_key "jobs", "jobs", column: "replaced_by_id", on_delete: :nullify
  add_foreign_key "news_item_reactions", "news_items"
  add_foreign_key "news_items", "companies"
  add_foreign_key "open_source_projects", "companies"
  add_foreign_key "people", "users", on_delete: :nullify
  add_foreign_key "photo_albums", "conferences"
  add_foreign_key "photo_albums", "events"
  add_foreign_key "posts", "events"
  add_foreign_key "posts", "people", column: "author_id"
  add_foreign_key "product_events", "users", on_delete: :nullify
  add_foreign_key "proposal_offered_dates", "events", on_delete: :cascade
  add_foreign_key "proposal_offered_dates", "proposals", on_delete: :cascade
  add_foreign_key "proposals", "users", on_delete: :cascade
  add_foreign_key "recruiters", "companies"
  add_foreign_key "recruiters", "users", on_delete: :cascade
  add_foreign_key "revisions", "api_tokens"
  add_foreign_key "revisions", "users", on_delete: :nullify
  add_foreign_key "schedule_block_slots", "schedule_blocks"
  add_foreign_key "schedule_block_slots", "talks"
  add_foreign_key "schedule_blocks", "conferences"
  add_foreign_key "sponsor_packages", "conferences"
  add_foreign_key "sponsor_tiers", "conferences"
  add_foreign_key "sponsorships", "companies"
  add_foreign_key "sponsorships", "sponsor_tiers"
  add_foreign_key "talk_speakers", "companies"
  add_foreign_key "talk_speakers", "people"
  add_foreign_key "talk_speakers", "talks"
  add_foreign_key "talks", "companies"
  add_foreign_key "talks", "conferences"
  add_foreign_key "talks", "events"
  add_foreign_key "ticket_tiers", "conferences"
  add_foreign_key "user_emails", "users", on_delete: :cascade
  add_foreign_key "user_oauth_providers", "users"
  add_foreign_key "user_profiles", "users", on_delete: :cascade
  add_foreign_key "video_chapters", "talks"
  add_foreign_key "video_chapters", "videos"
  add_foreign_key "videos", "companies", column: "presenter_company_id"
  add_foreign_key "videos", "conferences"
  add_foreign_key "videos", "events"
end
