# Demo data for development: bin/rails db:seed (or db:reset).
# It uses images from spec/fixtures/images.

# db:prepare runs the seeds when it sets up an empty database: keep the demo data out of production.
# To load it there on purpose: DISABLE_DATABASE_ENVIRONMENT_CHECK=1 bin/rails db:seed:replant
unless Rails.env.local? || ENV["DISABLE_DATABASE_ENVIRONMENT_CHECK"]
  warn "Seeds are demo data for development, skip in #{Rails.env} (set DISABLE_DATABASE_ENVIRONMENT_CHECK=1 to load them)."
  return
end

if Question.exists?
  warn "The database has data already, skip seeds. Run `bin/rails db:seed:replant` to start from scratch."
  return
end

# Define seed helpers within a refinement, so it's safe to load seeds
# anywhere without polluting the Object globally
using(Module.new do
  refine Kernel do
    def fixture_file(name) = Rails.root.join("spec/fixtures/images", name).open

    # An image in rich text (a reply or a comment)
    def image(name)
      blob = ActiveStorage::Blob.create_and_upload!(io: fixture_file(name), filename: name)
      ActionText::Attachment.from_attachable(blob).to_html
    end
  end
end)

year = Date.current.year

# Users
# Sign in with the developer login (any of the emails); Carol is an admin (/admin)
alice = User.create!(name: "Alice Smith", email: "alice@example.com")
alice.avatar.attach(io: fixture_file("alien.jpeg"), filename: "alien.jpeg")
bob = User.create!(name: "Bob Cat", email: "bob@example.com")
bob.avatar.attach(io: fixture_file("cat.jpeg"), filename: "cat.jpeg")
carol = User.create!(name: "Carol Martian", email: "carol@example.com", admin: true)
dave = User.create!(name: "Dave Orbit", email: "dave@example.com")
dave.avatar.attach(io: fixture_file("planet.jpeg"), filename: "planet.jpeg")
# Erin reads in Spanish: questions show their Spanish translations, other replies show the "Translate" button
erin = User.create!(name: "Erin Navidad", email: "erin@example.com", ui_settings: {content_locale: "es"})
erin.avatar.attach(io: fixture_file("gift.jpeg"), filename: "gift.jpeg")
frank = User.create!(name: "Frank React", email: "frank@example.com")
frank.avatar.attach(io: fixture_file("atom.jpeg"), filename: "atom.jpeg")

# Questions (with Spanish translations, see AppConfig.content_locales).
# They are active (published) at once, so that the calendar shows them before their days.
def translation(locale, **fields) = Translation.new(locale:, fields:)

day_1_question = Question.create!(
  title: "First pic of the year",
  body: "<p>Share your <strong>first photo</strong> of #{year}, and a few words about it.</p>",
  publish_date: Date.new(year, 12, 1),
  active: true,
  translations: [
    translation("es", title: "La primera foto del año", body: "<p>Comparte tu <strong>primera foto</strong> de #{year} y unas palabras sobre ella.</p>")
  ],
  original_locale: "en"
)
day_1_question.cover.attach(io: fixture_file("1.jpeg"), filename: "1.jpeg")

album_question = Question.create!(
  title: "Album of the year",
  body: "<p>What have you listened the most this year or music album released this year and didn't disappoint you?</p>",
  publish_date: Date.new(year, 12, 8),
  active: true,
  translations: [
    translation("es", title: "Álbum del año", body: "<p>¿Qué es lo que más has escuchado este año o qué álbum publicado este año no te decepcionó?</p>"),
    translation("de", title: "Album des Jahres", body: "<p>Was hast du dieses Jahr am meisten gehört oder welches in diesem Jahr veröffentlichte Album hat dich nicht enttäuscht?</p>"),
    translation("fr", title: "Album de l'année", body: "<p>Qu'est-ce que tu as le plus écouté cette année, ou quel album sorti cette année ne t'a pas déçu ?</p>"),
    translation("ru", title: "Альбом года", body: "<p>Что вы слушали чаще всего в этом году или какой альбом, вышедший в этом году, вас не разочаровал?</p>")
  ],
  original_locale: "en"
)
album_question.cover.attach(io: fixture_file("4.jpeg"), filename: "4.jpeg")

day_2_question = Question.create!(
  title: "Museumiality",
  body: "<p>What interesting museum or exhibition did you visit this year? Tell us:</p><ul><li>what it is and where,</li><li>why everyone should see it.</li></ul>",
  publish_date: Date.new(year, 12, 9),
  active: true,
  translations: [
    translation("es", title: "Museos", body: "<p>¿Qué museo o exposición interesante visitaste este año? Cuéntanos:</p><ul><li>qué es y dónde está,</li><li>por qué todos deberían verlo.</li></ul>")
  ],
  original_locale: "en"
)
day_2_question.cover.attach(io: fixture_file("2.jpeg"), filename: "2.jpeg")

day_3_question = Question.create!(
  title: "Code theme",
  body: "<p>Which color theme did you use in your editor most of the time this year? Need ideas? Look at <a href=\"https://vscodethemes.com\">vscodethemes.com</a>.</p>",
  publish_date: Date.new(year, 12, 15),
  active: true,
  original_locale: "en"
)
day_3_question.cover.attach(io: fixture_file("3.jpeg"), filename: "3.jpeg")

# Replies
alice_reply = Reply.create!(
  body: "<p>Here is my first photo: breakfast on January 1st!</p><p>🍳</p>",
  question: day_1_question,
  user: alice,
  original_locale: "en"
)

bob_reply = Reply.create!(
  body: "I visited the <strong>Hermitage</strong>, highly recommend it",
  question: day_2_question,
  user: bob,
  original_locale: "en"
)

Reply.create!(
  body: "I have a tradition: I take no photos on the first day of the year 😁",
  question: day_1_question,
  user: carol,
  original_locale: "en"
)

# Comments in other languages (the "Translate" button shows them in the reader's language)
Comment.create!(
  body: "<p>¡Qué buena pinta! Yo empecé el año con churros y chocolate 🍫</p>",
  original_locale: "es",
  reply: alice_reply,
  user: bob
)

Comment.create!(
  body: "<p>Эрмитаж — мой любимый музей! Обязательно загляните в зал импрессионистов.</p>",
  original_locale: "ru",
  reply: bob_reply,
  user: carol
)

# More replies (some with images), with comment threads and reactions
dave_pic = Reply.create!(
  body: "<p>A soap bubble, shot on New Year's morning with a macro lens 🫧</p>#{image("1.jpeg")}",
  question: day_1_question,
  user: dave,
  original_locale: "en"
)

erin_pic = Reply.create!(
  body: "<p>Mi primera foto: los regalos que quedaron bajo el árbol 🎁</p>#{image("2.jpeg")}",
  original_locale: "es",
  question: day_1_question,
  user: erin
)

frank_theme = Reply.create!(
  body: "<p><strong>One Dark Pro</strong>, as every year. Here is my setup:</p>#{image("3.jpeg")}",
  question: day_3_question,
  user: frank,
  original_locale: "en"
)

carol_theme = Reply.create!(
  body: "<p>Solarized Light. Yes, light. I code in the sun ☀️</p>",
  question: day_3_question,
  user: carol,
  original_locale: "en"
)

frank_museum = Reply.create!(
  body: "<p>The <strong>Computer History Museum</strong> in Mountain View: they have a working PDP-1.</p>",
  question: day_2_question,
  user: frank,
  original_locale: "en"
)

album_replies = {
  alice => "<p><em>Blue Hour</em> on repeat all spring. Every track is a short story.</p>",
  bob => "<p>I mostly listened to <strong>lo-fi beats</strong> while I coded. Does it count as an album? 🎧</p>",
  dave => "<p>An old one: <em>Selected Ambient Works</em>. It still sounds like the future.</p>#{image("4.jpeg")}",
  frank => "<p>The soundtrack of the game I played all winter. Better than the game itself.</p>"
}.to_h { |user, body| [user, Reply.create!(body:, question: album_question, user:, original_locale: "en")] }

album_replies[erin] = Reply.create!(
  body: "<p>Este año escuché mucho flamenco moderno. ¡Os lo recomiendo!</p>",
  original_locale: "es",
  question: album_question,
  user: erin
)

[
  [album_replies[bob], alice, "<p>Lo-fi counts. My whole year was one long lo-fi playlist.</p>"],
  [album_replies[bob], dave, "<p>Which playlist? Share the link, please 🙏</p>"],
  [album_replies[bob], erin, "<p>¡Yo también! Es perfecto para concentrarse.</p>", "es"],
  [album_replies[bob], bob, "<p>I will post it tomorrow, it has 300 tracks 😅</p>"],
  [album_replies[dave], frank, "<p>A classic. Track 3 is my favorite.</p>"],
  [album_replies[erin], carol, "<p>Any names? I know nothing about modern flamenco.</p>"],
  [dave_pic, alice, "<p>Wow, it looks like a planet!</p>"],
  [dave_pic, bob, "<p>I thought it was a photo from a telescope 🔭</p>"],
  [erin_pic, dave, "<p>Nice wrapping! Who got the red one?</p>"],
  [frank_theme, carol, "<p>Dark themes are for vampires 🧛</p>"],
  [frank_theme, alice, "<p>Same theme, same font. We have good taste.</p>"]
].each do |reply, user, body, locale|
  Comment.create!(reply:, user:, body:, original_locale: locale || "en")
end

[
  [alice_reply, bob, "heart"], [alice_reply, dave, "like"],
  [dave_pic, alice, "heart"], [dave_pic, bob, "heart"], [dave_pic, frank, "confetti"], [dave_pic, erin, "heart"],
  [erin_pic, carol, "confetti"], [erin_pic, alice, "like"],
  [frank_theme, alice, "like"], [frank_theme, dave, "robot"], [carol_theme, frank, "laugh"],
  [album_replies[bob], alice, "laugh"], [album_replies[bob], frank, "like"],
  [album_replies[dave], frank, "bulb"], [album_replies[erin], carol, "heart"],
  [bob_reply, frank, "like"], [frank_museum, dave, "bulb"]
].each do |reactable, user, kind|
  Reaction.create!(reactable:, user:, kind:)
end

Reaction.create!(reactable: Comment.find_by!(user: bob, reply: album_replies[bob]), user: dave, kind: "laugh")

# Followers of replies (the author and the commenters get notifications about new comments)
Reply.includes(:comments).find_each do |reply|
  [reply.user, *reply.comments.map(&:user)].uniq.each { reply.subscribe(it) }
end

# Who follows whom (the notifications about new replies of the followees)
[[alice, bob], [alice, dave], [bob, alice], [dave, frank], [erin, dave], [frank, carol], [carol, alice]].each do |follower, followee|
  User::Follow.create!(follower:, followee:)
end
