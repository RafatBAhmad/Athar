/// Public pages Google and the app stores ask for: a home page and the
/// privacy policy. Plain HTML, Arabic first, then English.
library;

const _style = '''
<style>
  :root { color-scheme: light dark; --bg:#0b0f1e; --fg:#ecEAf4; --muted:#9397b6; --accent:#f4b860; }
  @media (prefers-color-scheme: light) { :root { --bg:#fbfaf7; --fg:#1d2033; --muted:#5d6078; --accent:#a66a12; } }
  body { margin:0; background:var(--bg); color:var(--fg); font:17px/1.8 system-ui,-apple-system,"Segoe UI",Tahoma,sans-serif; }
  main { max-width:720px; margin:0 auto; padding:40px 20px 64px; }
  h1 { font-size:2rem; margin:0 0 4px; } h2 { font-size:1.2rem; margin-top:2em; color:var(--accent); }
  p, li { color:var(--fg); } .muted { color:var(--muted); font-size:.95rem; }
  a { color:var(--accent); } hr { border:0; border-top:1px solid #8884; margin:48px 0; }
  [dir=ltr] { text-align:left; }
</style>''';

String _page(String title, String body) => '''<!doctype html>
<html lang="ar" dir="rtl"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>$title</title>$_style</head>
<body><main>$body</main></body></html>''';

String _escape(String s) =>
    s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');

String homePage() => _page('أثر · Athar', '''
<h1>أثر</h1>
<p>تطبيق لحياة المسلم: الأوراد المرتبطة بأوقات الصلاة، وحفظ القرآن ومراجعته وتسميعه، ودفتر التدبر، والقراءة، وتحليلات تقيس الثبات لا الكثرة.</p>
<p><a href="/privacy">سياسة الخصوصية</a></p>
<hr>
<div dir="ltr">
<h1>Athar</h1>
<p>A Muslim life companion: prayer-anchored daily devotions, Quran memorization with review and recitation, a reflection journal, reading, and insights that measure consistency rather than volume.</p>
<p><a href="/privacy">Privacy policy</a></p>
</div>''');

String privacyPage({required String contactEmail, required String updated}) {
  final contact = contactEmail.isEmpty
      ? ''
      : '<a href="mailto:${_escape(contactEmail)}">${_escape(contactEmail)}</a>';
  return _page('سياسة الخصوصية · أثر', '''
<h1>سياسة الخصوصية</h1>
<p class="muted">آخر تحديث: $updated</p>

<h2>باختصار</h2>
<p>أثر يعمل على هاتفك. بلا حساب، يبقى كل ما تسجّله من عبادتك على هاتفك ولا يُرسل إلى أي مكان. إن سجّلت الدخول، يُحفظ سجلّك في حسابك على خادمنا ليتزامن بين أجهزتك. لا إعلانات، ولا أدوات تتبّع، ولا بيع لأي بيانات.</p>

<h2>ما يبقى على هاتفك دائماً</h2>
<ul>
  <li>موقعك، إن سمحت به: يُقرأ مرة واحدة لحساب مواقيت الصلاة على الهاتف، ولا يُرسل.</li>
  <li>التذكيرات والمنبّهات: يجدولها الهاتف نفسه.</li>
</ul>

<h2>النسخ الاحتياطي</h2>
<p>إن حفظت نسخة احتياطية، يُنشئ التطبيق ملفاً تحفظه أنت حيث تختار. لا نرى هذا الملف ولا نحتفظ بنسخة منه.</p>

<h2>الحساب (اختياري)</h2>
<p>التطبيق يعمل كاملاً بلا حساب. إن سجّلت الدخول بحساب Google أو Apple، نحفظ على خادمنا: بريدك الإلكتروني، واسمك كما يعطينا إياه Google أو Apple، ومعرّف حسابك لديهما، وتاريخ إنشاء الحساب وآخر دخول. لا نطلب كلمة مرور ولا نصل إلى أي شيء آخر في حسابك.</p>
<h2>المزامنة</h2>
<p>ما دمت مسجّلاً الدخول، يُحفظ سجلّك في حسابك ليعود إليك على أي هاتف تدخل منه: أورادك وإنجازها، وحفظك ومراجعتك وتسميعك، وتدبّراتك، وكتبك وفوائدها، وإعداداتك (مدينتك وطريقة الحساب). لا يراه غيرك، ولا نستخدمه لأي غرض آخر.</p>

<h2>حلقات القراءة</h2>
<p>إن أنشأت حلقة قراءة لكتاب أو انضممت إلى واحدة بكودها، يرى كل أعضاء تلك الحلقة الاسم الذي اخترت أن تظهر به فيها وعدد الصفحات التي قرأتها من كتابها، ومتى حدّثته. لا يرون بريدك ولا شيئاً آخر من سجلّك. تخرج من الحلقة متى شئت، وقائدها يستطيع إخراج أي عضو أو إنهاء الحلقة، وحذف حسابك يُخرجك من كل حلقاتك.</p>

<h2>المحتوى المشترك</h2>
<p>يُنزّل التطبيق الأذكار من خادمنا ويحفظها على هاتفك للعمل بلا إنترنت. هذا الطلب لا يحمل حسابك ولا شيئاً من بياناتك.</p>

<h2>أين تُحفظ البيانات</h2>
<p>يعمل خادمنا على Railway، وقاعدة بياناته في أوروبا. تسجيل الدخول تتولاه Google وApple وفق سياستيهما.</p>

<h2>حذف حسابك</h2>
<p>من التطبيق: الإعدادات ← الحساب ← حذف الحساب. يُحذف حسابك وكل ما زامنته من خادمنا فوراً، ويبقى ما على هاتفك كما هو${contact.isEmpty ? '' : '. ويمكنك أيضاً طلب ذلك بمراسلتنا على $contact'}. حذف التطبيق من هاتفك يحذف كل ما عليه.</p>

<h2>الأطفال</h2>
<p>لا نجمع عن قصد بيانات من أطفال دون الثالثة عشرة لإنشاء حساب.</p>

<h2>التغييرات</h2>
<p>إن تغيّرت هذه السياسة نحدّث تاريخها أعلاه، وننبّه في التطبيق إن كان التغيير جوهرياً.</p>
${contact.isEmpty ? '' : '<h2>التواصل</h2><p>$contact</p>'}

<hr>
<div dir="ltr">
<h1>Privacy policy</h1>
<p class="muted">Last updated: $updated</p>
<h2>In short</h2>
<p>Athar works on your phone. Without an account, everything you record of your worship stays on your phone and is not sent anywhere. If you sign in, your record is kept in your account on our server so it syncs between your devices. No ads, no trackers, no selling of any data.</p>
<h2>What always stays on your phone</h2>
<ul>
  <li>Your location, if you allow it: read once to compute prayer times on the phone, never sent.</li>
  <li>Reminders and alarms: scheduled by the phone itself.</li>
</ul>
<h2>Backups</h2>
<p>If you save a backup, the app creates a file that you keep wherever you choose. We never see it or keep a copy.</p>
<h2>Account (optional)</h2>
<p>The app works fully without an account. If you sign in with Google or Apple, our server stores your email, your name as Google or Apple provides it, your account identifier with them, and when the account was created and last used. We never ask for a password or access anything else in your account.</p>
<h2>Sync</h2>
<p>While you are signed in, your record is kept in your account so it comes back on any phone you sign in from: your awrad and their completion, memorization, reviews and recitations, reflections, books and benefits, and your settings (city and calculation method). No one else sees it, and we use it for nothing else.</p>
<h2>Reading circles</h2>
<p>If you create a reading circle for a book or join one with its code, every member of that circle sees the name you chose to show in it, how many pages of its book you have read, and when you last updated it. They never see your email or anything else in your record. You can leave a circle at any time; its leader can remove any member or end the circle; deleting your account takes you out of all of them.</p>
<h2>Shared content</h2>
<p>The app downloads adhkar from our server and keeps them on your phone for offline use. That request carries neither your account nor any of your data.</p>
<h2>Where data is kept</h2>
<p>Our server runs on Railway, with its database in Europe. Sign-in is handled by Google and Apple under their own policies.</p>
<h2>Deleting your account</h2>
<p>In the app: Settings → Account → Delete account. Your account and everything synced are removed from our server at once; what is on your phone stays${contact.isEmpty ? '' : '. You can also ask by writing to $contact'}. Deleting the app removes everything on your phone.</p>
<h2>Children</h2>
<p>We do not knowingly collect data from children under 13 to create an account.</p>
<h2>Changes</h2>
<p>If this policy changes we update the date above, and tell you in the app if the change is significant.</p>
${contact.isEmpty ? '' : '<h2>Contact</h2><p>$contact</p>'}
</div>''');
}

/// The page a shared circle link opens: what the circle reads and its code,
/// to type in the app. Members are never shown here.
String invitePage({required String code, String? name, String? bookTitle}) => _page('حلقة قراءة · أثر', name == null
    ? '''
<h1>لم نجد هذه الحلقة</h1>
<p class="muted">ربما انتهت، أو في الكود خطأ.</p>'''
    : '''
<h1>${_escape(name)}</h1>
<p>دعوة إلى حلقة قراءة في <strong>${_escape(bookTitle ?? '')}</strong>.</p>
<p>افتح تطبيق أثر ← الكتب ← حلقات القراءة ← انضم بكود، واكتب:</p>
<p style="font-size:2.4rem;letter-spacing:.3em;font-weight:700;color:var(--accent)" dir="ltr">${_escape(code)}</p>
<hr>
<div dir="ltr">
<p>An invitation to a reading circle for <strong>${_escape(bookTitle ?? '')}</strong>. In the Athar app: Books → Reading circles → Join with a code, and enter the code above.</p>
</div>''');
