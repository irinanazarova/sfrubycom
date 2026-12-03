# Request specs

A request spec checks the HTTP behavior of an endpoint: the status, the redirect, and the changes in the database. It does not check the HTML: a system spec checks what the user sees.

## The shared context

`spec/support/contexts/request.rb` gives every request spec:

- `user`: a `let` (`create(:user)`), signed in before each example;
- `request`: you define it; the shared context raises when it is missing;
- the subject: it runs `request` and returns the `response`.

Tag a spec (or a context) with `:noauth` to run it as a guest.

`user` is a `let`, so a record that needs it is a `let` too, not a `let_it_be`. Records that do not need `user` can be `let_it_be`.

## The structure

- The top-level `describe` is the path: `describe "/questions"`, `describe "/profile"`.
- One `describe` for each action: `describe "GET /"`, `describe "PATCH /"`, `describe "POST /replies/:reply_id/translation"`.
- `let(:request)` is always the request under test. Use `is_expected` and `expect { request }`.
- Query params go to `let(:params)`. A context or an example changes them (`params[:filter] = "active"`).
- A request with a payload has the form fields in `let(:form_params)` and wraps them in `let(:params)`. A context or an example changes `form_params`.

```ruby
describe "/profile" do
  describe "PATCH /" do
    let(:form_params) { {name: "New Name", ui_settings: {content_locale: "es", week_start: "0"}} }
    let(:params) { {user: form_params} }

    let(:request) { patch profile_path, params: }

    specify do
      is_expected.to redirect_to("/profile/edit")

      expect(user.reload.name).to eq("New Name")
    end

    specify "avatar" do
      form_params[:avatar] = fixture_file_upload(Rails.root.join("spec/fixtures/images/pixel.jpeg"), "image/jpeg")

      is_expected.to redirect_to("/profile/edit")
      expect(user.reload.avatar).to be_attached
    end

    specify "without name" do
      form_params[:name] = ""

      is_expected.to have_http_status(:unprocessable_content)
    end
  end
end
```

A Turbo Stream request: `post reply_translation_path(reply), as: :turbo_stream`.

A guest:

```ruby
context "as a guest", :noauth do
  specify do
    is_expected.to redirect_to("/auth/sign_in")
  end
end
```

## What to check

| Check | How |
|---|---|
| The status | `is_expected.to have_http_status(:ok)` |
| A redirect | `is_expected.to redirect_to("/profile/edit")` |
| A database change | `expect { request }.to change(user.replies, :count).by(1)` |
| No change | `expect { request }.not_to change(Reply, :count)` |
| Several changes | `.to change(...).and not_change(...)` |
| An enqueued job | `expect { request }.to have_enqueued_job(TranslationJob).with(reply, "es", user)` |
| An email | `expect { request }.to have_enqueued_mail(UserMailer, :magic_link)` |
| A broadcast | `expect { request }.to have_broadcasted_turbo_stream_to(question, :live, action: :update, target: ...)` |
| Another config | `around { \|ex\| AppConfig.with(oauth_registration: "closed", &ex) }` |

The test adapter ignores `broadcasting_to_others`: a broadcast to others still matches the sender here. System specs send `exclude_socket` to the AnyCable server (see the system-specs reference).

## N+1 tests

A request spec of a page with lists (the calendar `GET /`, the question page `GET /questions/:id`, the notifications `GET /notifications`, a profile page) has an `N+1` context with the `:n_plus_one` tag and a `populate` block:

```ruby
context "N+1", :n_plus_one do
  populate do |n|
    create_list(:reply, n, question:).each do |reply|
      create(:reaction, reactable: reply)
      create(:comment, reply:).then { create(:reaction, reactable: it) }
    end
  end

  specify do
    expect { get question_path(question) }.to perform_constant_number_of_queries
  end
end
```

- `populate` runs once for each scale factor (`n`). Create there everything that the page shows for each item.
- When a page shows a new resource (an association, an attachment, a count), add it to `populate`, so that the test catches a new N+1. Give some users avatars (`create(:user, :with_avatar)`) to cover the attachment queries.
- Write the request inside the expectation block. The block runs once for each scale factor, so the memoized `let(:request)` does not work there.
- When it fails, `n_plus_one_control` prints the query table (`show_table_stats` is on): look for a query whose count grows with `n`.

## Controller concerns

A concern of a controller has a controller spec of the class that includes it, with an anonymous controller that renders plain text or JSON (`spec/controllers/application_controller_spec.rb`):

```ruby
describe ApplicationController do
  context "UI locale" do
    controller do
      skip_authentication

      def index
        render plain: I18n.locale
      end
    end

    it "uses a supported language from Accept-Language" do
      request.headers["Accept-Language"] = "ru-RU"

      get :index

      expect(response.body).to eq("ru")
    end
  end
end
```
