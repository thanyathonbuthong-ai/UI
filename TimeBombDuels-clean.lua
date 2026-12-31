--[[
	TimeBomb Duels / PhantomXPro -- PARTIAL static lift, NOT recovered original source.

	How this was produced (no payload execution for the lift itself):
	- Outer Cypher layer was decoded statically beforehand (px-layer1.lua, ~1002 KB).
	- The inner VM is a Luraph-style proto table: return({protos}):Lf({names},"Fh",...)
	  The Lf name shuffle was simulated statically to map all 432 table entries.
	- All 10575 encrypted constants were decoded statically:
	  Qf = ascii85-variant (5 chars -> 4 bytes), Mf = xor with key,
	  Of = xor with reversed key, plus MBA arithmetic constant decoders.
	- 339 protos reachable from the main proto (fn_k) are emitted below with
	  decoded constants, globals, method names and upvalue cells ({value = ...}).
	- Control flow is still a state-machine dispatch (while true / if state == N);
	  original structure, local names and comments were NOT recovered.
	  Equivalence with the original was NOT verified by execution.

	Observed behavior trace (isolated Logger / Luraph engines, for reference):
	  print("PhantomX On Top Forever")
	  WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
	  WindUI:Popup({ Title = "Select Language / اختر اللغة", Buttons = { English, العربية } })
	  print("Done")
	Execution stops at the language popup in simulation; the code below is the
	full static lift behind that popup (createMainScript, Arabic/English
	localization tables, WindUI tabs/toggles, Arenas/Bomb/Speed features).
]]

local pack = function(...) return { [1] = { ... }, [2] = select("#", ...) } end
local unpack = function(o) local function m(i, j, k) if j > k then return end return i[j], m(i, j + 1, k) end return m(o[1], 1, o[2]) end
local iter = (function() local q, i, s = type, getmetatable, pairs return function(u, v, w) if q(u) ~= "function" then local p = i(u) if p ~= nil and p.__iter ~= nil then return p.__iter(u) elseif (p and p.__call) == nil and q(u) == "table" then return s(u) end end return u, v, w end end)()
local setlist = function(e, f, ...) local h = { ... } local d = select("#", ...) for i = 1, d do e[f + i - 1] = h[i] end end
local fn_k, fn_q, fn_n, fn_l, fn_o, fn_p, fn_m, fn_Xb, fn_N, fn_t, fn_B, fn_Ga, fn_Ua, fn_Rb, fn_rd, fn_bb, fn_J, fn_Qb, fn_Ob, fn_nd, fn_dc, fn_cc, fn_Dc, fn_Va, fn_Pb, fn_Nb, fn_lb, fn_jc, fn_ud, fn_ia, fn_Bc, fn_td, fn_Ia, fn_rc, fn_ta, fn_fc, fn_ka, fn_Jc, fn_vb, fn_Sd, fn_Wa, fn_ad, fn__c, fn_H, fn_ga, fn_md, fn_Id, fn_Mc, fn_Ha, fn_Gc, fn_Vc, fn_db, fn_Ib, fn_Nc, fn_Tc, fn_xb, fn__a, fn_nb, fn_Xc, fn_Fd, fn_Ea, fn_zd, fn_sa, fn_mc, fn_Ac, fn_Ud, fn_Sa, fn_ha, fn_z, fn_Gd, fn_Lb, fn_va, fn_Y, fn_Rd, fn_ra, fn_I, fn_Oa, fn_Yb, fn_ba, fn_s, fn_Pa, fn_Qa, fn_ja, fn_Db, fn_Fa, fn_qc, fn_U, fn_Bd, fn_oa, fn_Od, fn_S, fn_Gb, fn_Ld, fn_F, fn__b, fn_za, fn_Da, fn_Qd, fn_Ec, fn_Ta, fn_Nd, fn_jd, fn_la, fn_R, fn_eb, fn_jb, fn_hc, fn_Aa, fn_Ra, fn_u, fn_Ya, fn_Qc, fn_Q, fn_E, fn_dd, fn_Hc, fn_Vb, fn_pc, fn_ic, fn_Yc, fn_yd, fn_V, fn_ab, fn_od, fn_ya, fn_ea, fn_Eb, fn_pb, fn_gb, fn_vc, fn_bc, fn_kb, fn__d, fn_Kc, fn_Kd, fn_qd, fn_Ma, fn_Sc, fn_gc, fn_Ka, fn_ld, fn_zc, fn_M, fn_ib, fn_sc, fn_pd, fn_Dd, fn_Cd, fn_yb, fn_K, fn_Tb, fn_Oc, fn_mb, fn_Ab, fn_Lc, fn_Pc, fn_Td, fn_Wc, fn_Hb, fn_P, fn_xd, fn_Ic, fn_Ja, fn_A, fn_bd, fn_ca, fn_r, fn_D, fn_yc, fn_cb, fn_C, fn_wd, fn_aa, fn_na, fn_fd, fn_wc, fn_ac, fn_Uc, fn_wb, fn_tb, fn_Xd, fn_Fc, fn_x, fn_fb, fn_Cb, fn_L, fn_xa, fn_sd, fn_O, fn_rb, fn_Vd, fn_uc, fn_kc, fn_ma, fn_zb, fn_pa, fn_wa, fn_T, fn_X, fn_Ba, fn_cd, fn_xc, fn_Bb, fn_Sb, fn_fa, fn_Ub, fn_Ca, fn_w, fn_kd, fn_Na, fn_tc, fn_Fb, fn_ub, fn_Wd, fn_Cc, fn_da, fn_hd, fn_ob, fn_ec, fn_ed, fn_ua, fn_Rc, fn_Ad, fn_hb, fn_id, fn_Wb, fn_La, fn_nc, fn_Ed, fn_W, fn_Hd, fn_G, fn_v, fn_y, fn_lc, fn_Md, fn_Kb, fn_Xa, fn_gd, fn_qb, fn_vd, fn_qa, fn_Pd, fn_oc, fn_Jb, fn_Mb, fn_Jd, fn_sb, fn_Ee, fn_te, fn_De, fn_Qe, fn_Pe, fn_Ie, fn_ze, fn_Hf, fn_Ff, fn_Ef, fn_Gf, fn_Df, fn_If, fn_nf, fn_be, fn_zf, fn_gf, fn_ff, fn_hf, fn_Ae, fn_xf, fn_tf, fn_uf, fn_ie, fn_Oe, fn_We, fn__e, fn_je, fn_pe, fn_wf, fn_ve, fn_de, fn_Ne, fn_ne, fn_ce, fn_ae, fn_if_, fn_Be, fn_Le, fn_qe, fn_Se, fn_Re, fn_Ge, fn_we, fn_mf, fn_lf, fn_Ce, fn_sf, fn_rf, fn_fe, fn_Yd, fn_jf, fn_kf, fn_df, fn_bf, fn_cf, fn_me, fn_oe, fn_Ve, fn_Kf, fn_Xe, fn_ge, fn_vf, fn_He, fn_yf, fn_Af, fn_Bf, fn_ue, fn_ye, fn_xe, fn_of, fn_pf, fn_Cf, fn_Fe, fn_Je, fn_Ke, fn_Jf, fn_ke, fn_le, fn_ee, fn_Me, fn_se, fn_re, fn_Ue, fn_Te, fn_ef, fn__f, fn_Ye, fn_af, fn_he, fn_qf

fn_k = function()
	return function(...)
	local _, d, n, o, j, c, q, r, a, s, u, g, e, l, i, t, b, m
	o = 175
	while true do
		if o == 9 then
			o, c, t = 86, print, "Done"
		elseif o == 59 then
			o = 9
			c(t)
		elseif o == 86 then
			c(t)
			return
		elseif o == 90 then
			e, l = 102, 157
			o = ((c and (100)) or 129)
		elseif o >= 91 and o <= 100 then
			c = j
			c = {value = c}
			t = _G
			a = t
			r = a.SelectedLanguage
			o = ((r and (153)) or (183))
		elseif o == 104 then
			i, j = i(j)
			c = i
			o = ((c and (165)) or 90)
		elseif o == 129 then
			c, o, t = print, 59, "Failed to load WindUI"
		elseif o == 136 then
			o = (1224 / o)
			s(b, u)
			s = fn_q({a, c, r})
			createMainScript = s
		elseif o >= 137 and o <= 164 then
			t.SelectedLanguage = r
			r, b, s = {}, "أهلاً وسهلاً في PhantomXPro", {}
			s.welcome = b
			b = "تنبيه هام:\nتشغيل السكربت يكون على مسؤوليتك الشخصية والكاملة، ونحن غير مسؤولين عن أي ضرر. مع أننا نعمل على تقديم سكربت بأعلى معايير الأمان الممكنة، هذا تحذير احتراطي في حال حدوث أي مشكلة غير متوقعة.نتمني لكم تجربة ممتعة"
			s.warning = b
			b = "انضم لسيرفر الديسكورد"
			s.discord = b
			b = "انضم للسيرڤر الرسمي للسكربت!\n• آخر التحديثات\n• مساعدة فنية\n• إقتراحات وتحسينات\n• تحديثات أمان\n\nالرابط: https://discord.gg/CgUa36sPNs"
			s.discordContent = b
			b = "نسخ الرابط وتفعيل السكربت"
			s.copyLink = b
			b = "تم نسخ الرابط"
			s.linkCopied = b
			b = "تم تفعيل السكربت!\nرابط الديسكورد في الحافظة"
			s.linkCopiedContent = b
			b = "تغيير اللغة إلى الإنجليزية"
			s.changeLanguage = b
			b = "جاري إعادة التشغيل..."
			s.languageChanged = b
			b = "تم إغلاق السكربت"
			s.scriptClosed = b
			b = "إشعار"
			s.notification = b
			b = "الميزات الرئيسية"
			s.mainFeatures = b
			b = "معلومات"
			s.info = b
			b = "انتقال"
			s.teleport = b
			b = "حركة"
			s.movement = b
			b = "رؤية"
			s.visuals = b
			b = "أخرى"
			s.other = b
			b = "مميزات برو"
			s.proXFeatures = b
			b = "إعدادات"
			s.settings = b
			b = "المطور"
			s.developer = b
			b = "الإعدادات"
			s.config = b
			b = "👤 اسمك: "
			s.yourName = b
			b = "🎫 يوزرك: "
			s.yourUsername = b
			b = "🆔 الآي دي: "
			s.yourId = b
			b = "📅 عمر الحساب: "
			s.accountAge = b
			b = "⚡ الهاك: "
			s.hack = b
			b = "🏆 فوزاتك: "
			s.wins = b
			b = "⚔️ قتلاتك: "
			s.kills = b
			b = "👥 اللاعبين: "
			s.players = b
			b = "📊 فريماتك: "
			s.fps = b
			b = "📡 البينق: "
			s.ping = b
			b = "ادخل نفس سيرفرك الحالي: Rejoin"
			s.rejoin = b
			b = "🚀 ابحث عن سيرفر سريع"
			s.findServer = b
			b = "جاري إعادة الدخول"
			s.reconnecting = b
			b = "جاري البحث"
			s.searchingServer = b
			b = "وجدنا سيرفر!"
			s.serverFound = b
			b = "ما لقينا"
			s.serverNotFound = b
			b = "Auto Join Arena"
			s.autoJoin = b
			b = "Automatically Join Arenas"
			s.autoJoinDesc = b
			b = "شغّل الأوتو جوين"
			s.enableAutoJoin = b
			b = "طفيه اذا بتدخل انت بيدك مب اوتو"
			s.disableAutoJoin = b
			b = "طريقة الدخول"
			s.joinMethod = b
			b = "اللاعب المستهدف"
			s.targetPlayer = b
			b = "اختار الساحة"
			s.selectArena = b
			b = "اظهر الساحة المختارة"
			s.showArena = b
			b = "بيظهر لك الساحة اللي اخترتها"
			s.showArenaDesc = b
			b = "Auto Ready"
			s.autoReady = b
			b = "يضغط استعداد تلقائي"
			s.autoReadyDesc = b
			b = "اوتو ستريك"
			s.autoStreak = b
			b = "يدور أرينا مناسبة، يقف، يستعد، ويشغل الحماية تلقائيًا كل مباراة"
			s.autoStreakDesc = b
			b = "نمط اللعب"
			s.streakMode = b
			b = "كم لاعب لكل فريق"
			s.streakModeDesc = b
			b = "جاري البحث عن أرينا..."
			s.streakStatus = b
			b = "لقينا أرينا! جاري الانضمام..."
			s.streakFound = b
			b = "بانتظار بداية المباراة..."
			s.streakWaiting = b
			b = "المباراة شغالة، الحماية مفعّلة"
			s.streakMatchActive = b
			b = "منع الطرد للخمول"
			s.antiAfkEnabled = b
			b = "يمنع روبلوكس من طردك بسبب عدم الحركة"
			s.antiAfkDesc = b
			b = "Teleport Tools"
			s.teleportTools = b
			b = "Teleport anywhere quickly"
			s.teleportDesc = b
			b = "احفظ مكاني الحالي"
			s.savePosition = b
			b = "رح للمكان المحفوظ"
			s.goToSaved = b
			b = "تشغيل الأوتو فولو"
			s.autoFollow = b
			b = "بيظهر زر الأوتو على الشاشة"
			s.autoFollowDesc = b
			b = "ارجع زر الأوتو لمكانه"
			s.resetAutoFollow = b
			b = "تثبيت زر الأوتو"
			s.pinAutoButton = b
			b = "يثبت زر الأوتو على الشاشة وينفكه بالضغط مرة ثانية"
			s.pinAutoButtonDesc = b
			b = "اوتو هولد"
			s.autoHold = b
			b = "لازم يكون الأوتو فولو شغال معاه. لما تاخذ القنبلة، يمسكها ويراوغ الخصم لين ما يوصل وقت القنبلة للرقم اللي تحدده، وبعدها يسلمها تلقائيًا عن طريق الأوتو فولو"
			s.autoHoldDesc = b
			b = "إعدادات اوتو هولد"
			s.autoHoldSettings = b
			b = "وقت التسليم (بالثواني)"
			s.autoHoldTimer = b
			b = "لما وقت القنبلة يوصل لهذا الرقم أو أقل، يوقف المراوغة ويسلمها تلقائيًا"
			s.autoHoldTimerDesc = b
			b = "مسافة المراوغة"
			s.autoHoldDistance = b
			b = "أقرب مسافة من الخصم يبدأ يراوغه فيها عشان ما ياخذ منك القنبلة قبل الوقت"
			s.autoHoldDistanceDesc = b
			b = "تنبيه"
			s.autoHoldWarnTitle = b
			b = "اوتو هولد تابع للأوتو فولو، لازم تشغل الأوتو فولو معاه عشان يشتغل صح"
			s.autoHoldWarnDesc = b
			b = "ملاحظات مهمة"
			s.importantNotes = b
			b = "• لا تشغل الأوتو وأنت مفعل السرعة العالية • الأوتو يشتغل فقط عندما تملك القنبلة • إذا علق جرب تقفل وتفتح الأوتو مرة ثانية • إذا ضيعت الزر اضغط على زرار \"إرجاع\" والزر بيرجعلك"
			s.notesDesc = b
			b = "إعدادات الأوتو المتقدمة"
			s.autoFollowSettings = b
			b = "مسافة المراوغة"
			s.strafeDistance = b
			b = "إعدادات عشوائية"
			s.randomSettings = b
			b = "المسافة اللي يبدأ عندها المراوغة يمين ويسار"
			s.strafeDistanceDesc = b
			b = "قوة التمايل"
			s.strafeAmplitude = b
			b = "عرض حركة المراوغة يمين ويسار"
			s.strafeAmplitudeDesc = b
			b = "سرعة التمايل"
			s.strafeSpeed = b
			b = "سرعة المراوغة يمين ويسار"
			s.strafeSpeedDesc = b
			b = "مدة الملاحقة"
			s.followDuration = b
			b = "كم ثانية يلاحق الخصم قبل ما يدور على هدف جديد"
			s.followDurationDesc = b
			b = "أقرب مسافة"
			s.minDistance = b
			b = "أقرب مسافة يوقف عندها عن الخصم"
			s.minDistanceDesc = b
			b = "سرعة الالتفاف"
			s.rotationSpeed = b
			b = "سرعة دوران جسمك ناحية الخصم"
			s.rotationSpeedDesc = b
			b = "قوة الالتصاق"
			s.adhesionForce = b
			b = "أقرب مسافة يلتصق فيها بالخصم عشان يسلمه القنبلة"
			s.adhesionForceDesc = b
			b = "تأخير رد الفعل"
			s.reactionDelay = b
			b = "ينتظر هذي المدة قبل ما يتحرك للعدو عشان يبان طبيعي، 0.0 = يتحرك فورًا"
			s.reactionDelayDesc = b
			b = "نظام السرعة"
			s.speedSettings = b
			b = "تحكم في سرعتك"
			s.speedDesc = b
			b = "اختر نوع السرعة"
			s.speedType = b
			b = "اختار السرعة الي تناسب لعبك"
			s.speedTypeDesc = b
			b = "Speed 1"
			s.speed1 = b
			b = "Speed 2"
			s.speed2 = b
			b = "مستوي السرعة (0-10)"
			s.speedLevel = b
			b = "تشغيل السرعة"
			s.enableSpeed = b
			b = "1-5 خفيفة / 6-10 سريعة جداً"
			s.speedDesc2 = b
			b = "الطيران"
			s.flightFeatures = b
			b = "تحكم في الطيران"
			s.flightDesc = b
			b = "طيران"
			s.enableFlight = b
			b = "بتطير و بيظهر لكل اذا في قيم"
			s.flightDesc2 = b
			b = "سرعة الطيران (50-200)"
			s.flightSpeed = b
			b = "وقف الطيران"
			s.stopFlight = b
			b = "دبل نط"
			s.doubleJump = b
			b = "نط مرتين في الهواء"
			s.doubleJumpDesc = b
			b = "دبل نط مفعل"
			s.doubleJumpEnabled = b
			b = "دبل نط موقف"
			s.doubleJumpDisabled = b
			b = "وول هوب"
			s.wallHop = b
			b = "يخليك تنط من على الجدران للأعلى عن طريق ملامستها"
			s.wallHopDesc = b
			b = "وضع الاختفاء"
			s.invisibleMode = b
			b = "يتحول لشبح متحرك - دائرة حمراء تظهر عند التفعيل"
			s.invisibleModeDesc = b
			b = "إعدادات الرؤية"
			s.visualSettings = b
			b = "حسّن رؤيتك وأداء اللعبة"
			s.visualDesc = b
			b = "تشغيل اضاءة احترافية"
			s.enableLighting = b
			b = "يضيف تأثيرات Bloom و ColorCorrection و SunRays"
			s.lightingDesc = b
			b = "Anti Lag فائق القوة"
			s.antiLag = b
			b = "تحسين أداء هائل وتعطيل كل المؤثرات الثقيلة"
			s.antiLagDesc = b
			b = "سكربتات أخرى"
			s.otherScripts = b
			b = "سكربتات وميزات إضافية"
			s.otherDesc = b
			b = "Headless"
			s.headless = b
			b = "إخفاء الرأس (يظهر لك فقط)"
			s.headlessDesc = b
			b = "Korblox"
			s.korblox = b
			b = "تغيير الرجل اليمنى إلى Korblox (يظهر لك فقط)"
			s.korbloxDesc = b
			b = "نظام الرقص الجديد"
			s.newDanceSystem = b
			b = "تفعيل زر الرقص"
			s.enableDanceButton = b
			b = "يظهر دائرة حمراء قابلة للسحب"
			s.enableDanceButtonDesc = b
			b = "اختر الرقصة"
			s.selectDance = b
			b = "اختار رقصة ثم اضغط على الدائرة الحمراء"
			s.selectDanceDesc = b
			b = "تغيير المظهر"
			s.skinChanger = b
			b = "اكتب اسم أي لاعب عشان تاخذ مظهره"
			s.skinChangerDesc = b
			b = "اسم اللاعب"
			s.skinChangerNameInput = b
			b = "اكتب اسم المستخدم بالضبط"
			s.skinChangerNameDesc = b
			b = "تغيير المظهر"
			s.changeSkin = b
			b = "يطبق مظهر الاسم المكتوب فوق"
			s.changeSkinDesc = b
			b = "الرجوع للمظهر الأصلي"
			s.resetSkin = b
			b = "يرجعك لمظهرك الطبيعي"
			s.resetSkinDesc = b
			b = "مظهر عشوائي"
			s.randomSkin = b
			b = "يولد اسم عشوائي (4-10 حروف) ويطبق مظهره"
			s.randomSkinDesc = b
			b = "تم تغيير المظهر بنجاح"
			s.skinChangeSuccess = b
			b = "ما لقينا هذا اللاعب، تأكد من الاسم"
			s.skinChangeFail = b
			b = "رجعت لمظهرك الأصلي"
			s.skinResetSuccess = b
			b = "رقصة 1"
			s.dance1 = b
			b = "رقصة 2"
			s.dance2 = b
			b = "رقصة 3"
			s.dance3 = b
			b = "وداع"
			s.wave = b
			b = "تأشير"
			s.point = b
			b = "ضحك"
			s.laugh = b
			b = "تصفيق"
			s.cheer = b
			b = "ميزات ProX"
			s.proxFeatures = b
			b = "اوتو باس بومب"
			s.autoPassBomb = b
			b = "اذا معك القنبلة بيعطيها ل خصمك"
			s.autoPassBombDesc = b
			b = "التسليم حسب وقت القنبلة"
			s.bombTimerLimit = b
			b = "لو فعّلته، بيعطي القنبلة بس لما يوصل وقتها للرقم المحدد بالسلايدر (بدل ما يعطيها فورًا)"
			s.bombTimerLimitDesc = b
			b = "الوقت المحدد للتسليم (بالثواني)"
			s.bombTimerValue = b
			b = "لما يوصل وقت القنبلة لهذا الرقم أو أقل، بيبدأ التسليم"
			s.bombTimerValueDesc = b
			b = "اوتو جراب بومب"
			s.autoGrabBomb = b
			b = "يروح تلقائيًا لأقرب لاعب معه قنبلة عشان ياخذها"
			s.autoGrabBombDesc = b
			b = "ريتش"
			s.reach = b
			b = "يكبر حجم أطراف اللاعبين الثانيين عشان تلمسهم من بعيد"
			s.reachDesc = b
			b = "حجم الريتش"
			s.reachLevel = b
			b = "كل ما زاد الرقم زاد حجم الريتش (0 = بدون ريتش)"
			s.reachLevelDesc = b
			b = "‍ طريقة الهروب"
			s.evasionMethod = b
			b = "نظام الهروب من القنبلة"
			s.bombEvasion = b
			b = "يهرب من اللاعبين اللي عندهم قنبلة"
			s.bombEvasionDesc = b
			b = "مضاد نار"
			s.antiFire = b
			b = "مضاد ل نار بيمنعك توقع"
			s.antiFireDesc = b
			b = "Special Jump"
			s.powerJump = b
			b = "يخلي اللاعب ينط حتى في الماپات اللي ما تدعم النط، عن طريق زر يظهر على الشاشة"
			s.powerJumpDesc = b
			b = "قوة القفز"
			s.powerJumpForce = b
			b = "كل ما زاد الرقم زادت قوة القفز للأعلى"
			s.powerJumpForceDesc = b
			b = "وضع التصوير"
			s.recordingMode = b
			b = "يخفي كل أزرار وميزات السكربت أثناء التصوير"
			s.recordingModeDesc = b
			b = "تنبيه استخدم كل شي بحظر"
			s.warningText = b
			b = "كل شي شغلة بحظر اذا احد صورك بتبلع بان"
			s.warningDesc = b
			b = "إعدادات السكربت"
			s.scriptSettings = b
			b = "خصص السكربت على كيفك"
			s.scriptDesc = b
			b = "مدير الإعدادات"
			s.configManagerTitle = b
			b = "احفظ كل إعداداتك الحالية باسم مخصص، أو حمّل/احذف كونفيج سابق."
			s.configManagerDesc = b
			b = "إظهار / إخفاء الواجهة"
			s.toggleUITitle = b
			b = "اضغط على الزر تحت أو اضغط المفتاح المحدد لإظهار/إخفاء الواجهة."
			s.toggleUIDesc = b
			b = "إظهار / إخفاء الواجهة"
			s.toggleUIButton = b
			b = "مفتاح إظهار/إخفاء الواجهة"
			s.toggleUIKeyTitle = b
			b = "المفتاح الافتراضي لإظهار/إخفاء الواجهة"
			s.toggleUIKeyDesc = b
			b = "تم تعيين المفتاح"
			s.keybindSetTitle = b
			b = "زر إظهار/إخفاء الواجهة صار:"
			s.keybindSetDesc = b
			b = "خطأ بالمفتاح"
			s.keybindErrorTitle = b
			b = "المفتاح غير مدعوم، جرب مفتاح ثاني"
			s.keybindErrorDesc = b
			b = "حفظ الإعدادات"
			s.SAVE_CONFIG = b
			b = "تحميل الإعدادات"
			s.LOAD_CONFIG = b
			b = "حذف الإعدادات"
			s.DELETE_CONFIG = b
			b = "اختر السمة"
			s.selectTheme = b
			b = "أقفل السكربت"
			s.closeScript = b
			b = "إعدادات الاختفاء"
			s.invisibleSettings = b
			b = "العودة للمكان عند الإغلاق"
			s.tpOnClose = b
			b = "إخفاء الجسم الحقيقي"
			s.hideRealBody = b
			b = "اختراق الجدران"
			s.noclipInvisible = b
			b = "طيران في وضع الاختفاء"
			s.flyInvisible = b
			b = "قفل اتجاه الكاميرا"
			s.lockCamera = b
			b = "سرعة الشبح"
			s.ghostSpeed = b
			b = "قوة القفز"
			s.ghostJump = b
			b = "اوتو دعس"
			s.autoBackshot = b
			b = "يروح تلقائيًا لأقرب لاعب واقع على الأرض ويوقف جنبه"
			s.autoBackshotDesc = b
			b = "Cypher"
			s.developerName = b
			b = "مطور سكربتات Roblox"
			s.developerDesc = b
			b = "انضم لسيرفر الديسكورد"
			s.joinDiscord = b
			b = "الإصدار 2.6.0"
			s.version = b
			b = "تواصل مع المطور"
			s.contactDev = b
			b = "سجل التحديثات"
			s.mainFeaturesList = b
			b = "أحدث التحديثات"
			s.updateLogRecent = b
			b = "إصلاح مشكلة الريتش (كان يفضل شغال بعد الإغلاق أحيانًا)\nإصلاح تعارض الأوتو فولو مع Shift Lock\nإضافة Special Jump - قفز حتى بالماپات اللي ما تدعم النط\nإضافة Wall Hop - نط من على الجدران"
			s.updateLogRecentDesc = b
			b = "الأنظمة الأساسية"
			s.updateLogCore = b
			b = "نظام Config كامل (حفظ/تحميل/حذف + تحميل تلقائي)\nتحديث نظام Auto Follow بالكامل\nإضافة اوتو هولد وسلايدر وقت تسليم القنبلة\nتحسينات أداء لتقليل اللاق"
			s.updateLogCoreDesc = b
			b = "ميزات إضافية"
			s.updateLogExtra = b
			b = "زر Toggle UI + Keybind لفتح وإغلاق الواجهة\nإضافة Reach مع سلايدر تحكم بالحجم\nإضافة Auto Grab Bomb واوتو دعس\nتغيير اسم تبويب ProXFeatures إلى مميزات برو"
			s.updateLogExtraDesc = b
			b = "آخر التحديثات:\n\n• نظام Config كامل (حفظ/تحميل/حذف الإعدادات + تحميل تلقائي)\n• زر Toggle UI + Keybind لفتح وإغلاق الواجهة\n• حذف أزرار: Go Above Map, Go to Nearest Enemy, Update Script, FakeLag\n• تغيير اسم تبويب ProXFeatures إلى \"مميزات برو\"\n• تحسينات أداء لتقليل اللاق\n• تحديث نظام Auto Follow\n• إضافة زر Reach + سلايدر تحكم بحجمه\n• إضافة زر Auto Grab Bomb\n• إضافة زر اوتو دعس (Auto Backshot)\n• سلايدر وقت تسليم القنبلة (Bomb Timer)\n• إضافة زر اوتو هولد (Auto Hold)\n• إصلاحات عامة على أنظمة الأوتو"
			s.mainFeaturesDesc = b
			b = "سيرفر ديسكورد PhantomX الرسمي"
			s.discordServerTitle = b
			b = "• Members: {members}\n• Online: {online}\n\n━━━━━━━━━━━━━━━━━━━━\nUpdates • Support • Events"
			s.discordServerDesc = b
			b = "نسخ الرابط"
			s.copyInvite = b
			b = "تم نسخ رابط الديسكورد!"
			s.inviteCopied = b
			b = "عدد الأعضاء"
			s.totalMembers = b
			b = "متصل الآن"
			s.onlineNow = b
			a = s
			r.Arabic = a
			s, b = {}, "Welcome to PhantomXPro"
			s.welcome = b
			b = "Important Warning:\nUsing this script is entirely at your own risk and responsibility. We are not responsible for any damage. Although we work to provide a script with the highest possible security standards, this is a precautionary warning in case any unexpected problem occurs. We hope you have an enjoyable experience"
			s.warning = b
			b = "Join Discord Server"
			s.discord = b
			b = "Join the official script server!\n• Latest updates\n• Technical support\n• Suggestions and improvements\n• Security updates\n\nLink: https://discord.gg/CgUa36sPNs"
			s.discordContent = b
			b = "Copy Link & Activate Script"
			s.copyLink = b
			b = "Link Copied"
			s.linkCopied = b
			b = "Script activated!\nDiscord link in clipboard"
			s.linkCopiedContent = b
			b = "Change Language to Arabic"
			s.changeLanguage = b
			b = "Restarting..."
			s.languageChanged = b
			b = "Script closed"
			s.scriptClosed = b
			b = "Notification"
			s.notification = b
			b = "Main Features"
			s.mainFeatures = b
			b = "Info"
			s.info = b
			b = "Teleport"
			s.teleport = b
			b = "Movement"
			s.movement = b
			b = "Visuals"
			s.visuals = b
			b = "Other"
			s.other = b
			b = "Pro Futures"
			s.proXFeatures = b
			b = "Settings"
			s.settings = b
			b = "Developer"
			s.developer = b
			b = "Config"
			s.config = b
			b = "👤 Your Name: "
			s.yourName = b
			b = "🎫 Username: "
			s.yourUsername = b
			b = "ID: "
			s.yourId = b
			b = "📅 Account Age: "
			s.accountAge = b
			b = "⚡ Hack: "
			s.hack = b
			b = "🏆 Wins: "
			s.wins = b
			b = "⚔️ Kills: "
			s.kills = b
			b = "👥 Players: "
			s.players = b
			b = "📊 FPS: "
			s.fps = b
			b = "📡 Ping: "
			s.ping = b
			b = "Rejoin Current Server"
			s.rejoin = b
			b = "🚀 Find Fast Server"
			s.findServer = b
			b = "Reconnecting..."
			s.reconnecting = b
			b = "Searching for server..."
			s.searchingServer = b
			b = "Server found!"
			s.serverFound = b
			b = "Not found"
			s.serverNotFound = b
			b = "Auto Join Arena"
			s.autoJoin = b
			b = "Automatically Join Arenas"
			s.autoJoinDesc = b
			b = "Enable Auto Join"
			s.enableAutoJoin = b
			b = "Disable if you want to join manually"
			s.disableAutoJoin = b
			b = "Join Method"
			s.joinMethod = b
			b = "Target Player"
			s.targetPlayer = b
			b = "Select Arena"
			s.selectArena = b
			b = "Show Selected Arena"
			s.showArena = b
			b = "Shows the arena you selected"
			s.showArenaDesc = b
			b = "Auto Ready"
			s.autoReady = b
			b = "Automatically presses Ready"
			s.autoReadyDesc = b
			b = "Auto Streak"
			s.autoStreak = b
			b = "Finds a matching arena, joins, readies up, and enables protection automatically each match"
			s.autoStreakDesc = b
			b = "Game Mode"
			s.streakMode = b
			b = "Players per team"
			s.streakModeDesc = b
			b = "Searching for an arena..."
			s.streakStatus = b
			b = "Found an arena! Joining..."
			s.streakFound = b
			b = "Waiting for match to start..."
			s.streakWaiting = b
			b = "Match active, protection enabled"
			s.streakMatchActive = b
			b = "Anti-AFK Kick"
			s.antiAfkEnabled = b
			b = "Prevents Roblox from kicking you for being idle"
			s.antiAfkDesc = b
			b = "Teleport Tools"
			s.teleportTools = b
			b = "Teleport anywhere quickly"
			s.teleportDesc = b
			b = "Save Current Position"
			s.savePosition = b
			b = "Go to Saved Position"
			s.goToSaved = b
			b = "Enable Auto Follow"
			s.autoFollow = b
			b = "Shows auto button on screen"
			s.autoFollowDesc = b
			b = "Reset Auto Button Position"
			s.resetAutoFollow = b
			b = "Pin Auto Button"
			s.pinAutoButton = b
			b = "Pins auto button to screen, unpins on second click"
			s.pinAutoButtonDesc = b
			b = "Auto Hold"
			s.autoHold = b
			b = "Requires Auto Follow to be enabled. When you pick up the bomb, it holds and dodges the nearest enemy until the bomb timer reaches your set value, then automatically hands it off through Auto Follow"
			s.autoHoldDesc = b
			b = "Auto Hold Settings"
			s.autoHoldSettings = b
			b = "Delivery Time (seconds)"
			s.autoHoldTimer = b
			b = "When the bomb timer reaches this value or lower, dodging stops and it auto-delivers"
			s.autoHoldTimerDesc = b
			b = "Dodge Distance"
			s.autoHoldDistance = b
			b = "Closest distance from an enemy to start dodging so they can't take the bomb early"
			s.autoHoldDistanceDesc = b
			b = "Notice"
			s.autoHoldWarnTitle = b
			b = "Auto Hold depends on Auto Follow, make sure Auto Follow is also enabled for it to work properly"
			s.autoHoldWarnDesc = b
			b = "Important Notes"
			s.importantNotes = b
			b = "• Don't enable auto when high speed is active • Auto only works when you have the bomb • If stuck, try toggling auto off/on • If button lost, press reset button"
			s.notesDesc = b
			b = "Advanced Auto Settings"
			s.autoFollowSettings = b
			b = "Dodge Distance"
			s.strafeDistance = b
			b = "Random Settings"
			s.randomSettings = b
			b = "Distance to start dodging left and right"
			s.strafeDistanceDesc = b
			b = "Dodge Strength"
			s.strafeAmplitude = b
			b = "Width of the left/right dodge movement"
			s.strafeAmplitudeDesc = b
			b = "Dodge Speed"
			s.strafeSpeed = b
			b = "How fast you dodge left and right"
			s.strafeSpeedDesc = b
			b = "Chase Duration"
			s.followDuration = b
			b = "How many seconds to chase before picking a new target"
			s.followDurationDesc = b
			b = "Closest Distance"
			s.minDistance = b
			b = "Closest distance to stop at from the target"
			s.minDistanceDesc = b
			b = "Turn Speed"
			s.rotationSpeed = b
			b = "How fast your body turns to face the target"
			s.rotationSpeedDesc = b
			b = "Stick Distance"
			s.adhesionForce = b
			b = "Closest distance to stick to the target to hand off the bomb"
			s.adhesionForceDesc = b
			b = "Reaction Delay"
			s.reactionDelay = b
			b = "Waits this long before moving to the enemy so it looks natural, 0.0 = moves instantly"
			s.reactionDelayDesc = b
			b = "Dual Speed System"
			s.speedSettings = b
			b = "Control your speed"
			s.speedDesc = b
			b = "Choose Speed Type"
			s.speedType = b
			b = "CHOOSE YOUR BEST SPEED"
			s.speedTypeDesc = b
			b = "Speed 1"
			s.speed1 = b
			b = "Speed 2"
			s.speed2 = b
			b = "Speed Level (1-10)"
			s.speedLevel = b
			b = "Enable Speed"
			s.enableSpeed = b
			b = "1-5 Stealth / 6-10 Very Fast"
			s.speedDesc2 = b
			b = "Flight Features"
			s.flightFeatures = b
			b = "Control advanced flight"
			s.flightDesc = b
			b = "Enable Flight"
			s.enableFlight = b
			b = "Fly and shows to everyone if enabled"
			s.flightDesc2 = b
			b = "Flight Speed (50-200)"
			s.flightSpeed = b
			b = "Stop Flight"
			s.stopFlight = b
			b = "Double Jump"
			s.doubleJump = b
			b = "Jump twice in air"
			s.doubleJumpDesc = b
			b = "Double Jump Enabled"
			s.doubleJumpEnabled = b
			b = "Double Jump Disabled"
			s.doubleJumpDisabled = b
			b = "Wall Hop"
			s.wallHop = b
			b = "Lets you hop upward off walls by touching them"
			s.wallHopDesc = b
			b = "Invisible Mode"
			s.invisibleMode = b
			b = "Turn into a moving ghost - Red circle appears when enabled"
			s.invisibleModeDesc = b
			b = "Visual Settings"
			s.visualSettings = b
			b = "Enhance your vision and game performance"
			s.visualDesc = b
			b = "Enable Professional Lighting"
			s.enableLighting = b
			b = "Adds Bloom, ColorCorrection and SunRays effects"
			s.lightingDesc = b
			b = "Ultra Anti Lag"
			s.antiLag = b
			b = "Massive performance boost and disable all heavy effects"
			s.antiLagDesc = b
			b = "Other Scripts"
			s.otherScripts = b
			b = "Additional scripts and features"
			s.otherDesc = b
			b = "Headless"
			s.headless = b
			b = "Remove head (visible only to you)"
			s.headlessDesc = b
			b = "Korblox"
			s.korblox = b
			b = "Change right leg to Korblox (visible only to you)"
			s.korbloxDesc = b
			b = "New Dance System"
			s.newDanceSystem = b
			b = "Enable Dance Button"
			s.enableDanceButton = b
			b = "Shows a draggable red circle"
			s.enableDanceButtonDesc = b
			b = "Select Dance"
			s.selectDance = b
			b = "Choose a dance then press the red circle"
			s.selectDanceDesc = b
			b = "Skin Changer"
			s.skinChanger = b
			b = "Enter any player's name to copy their look"
			s.skinChangerDesc = b
			b = "Player Name"
			s.skinChangerNameInput = b
			b = "Type the exact username"
			s.skinChangerNameDesc = b
			b = "Change Skin"
			s.changeSkin = b
			b = "Applies the appearance of the name entered above"
			s.changeSkinDesc = b
			b = "Reset to Original"
			s.resetSkin = b
			b = "Returns you to your normal appearance"
			s.resetSkinDesc = b
			b = "Random Avatar"
			s.randomSkin = b
			b = "Generates a random name (4-10 letters) and applies its look"
			s.randomSkinDesc = b
			b = "Skin changed successfully"
			s.skinChangeSuccess = b
			b = "Player not found, check the name"
			s.skinChangeFail = b
			b = "Reverted to your original skin"
			s.skinResetSuccess = b
			b = "Dance 1"
			s.dance1 = b
			b = "Dance 2"
			s.dance2 = b
			b = "Dance 3"
			s.dance3 = b
			b = "Wave"
			s.wave = b
			b = "Point"
			s.point = b
			b = "Laugh"
			s.laugh = b
			b = "Cheer"
			s.cheer = b
			b = "ProX Features"
			s.proxFeatures = b
			b = "Auto Pass Bomb"
			s.autoPassBomb = b
			b = "If you have the bomb, passes it to enemy"
			s.autoPassBombDesc = b
			b = "Time-Based Delivery"
			s.bombTimerLimit = b
			b = "If enabled, only passes the bomb once its timer reaches the slider value (instead of instantly)"
			s.bombTimerLimitDesc = b
			b = "Delivery Time (seconds)"
			s.bombTimerValue = b
			b = "When the bomb's remaining time reaches this or lower, delivery starts"
			s.bombTimerValueDesc = b
			b = "Auto Grab Bomb"
			s.autoGrabBomb = b
			b = "Automatically moves to the nearest enemy holding the bomb to grab it"
			s.autoGrabBombDesc = b
			b = "Reach"
			s.reach = b
			b = "Enlarges other players' limbs so you can touch them from farther away"
			s.reachDesc = b
			b = "Reach Size"
			s.reachLevel = b
			b = "Higher number = bigger reach (0 = no reach)"
			s.reachLevelDesc = b
			b = "‍ Evasion Method"
			s.evasionMethod = b
			b = "Bomb Evasion System"
			s.bombEvasion = b
			b = "Escapes from players who have the bomb"
			s.bombEvasionDesc = b
			b = "Anti Lava"
			s.antiFire = b
			b = "Anti-lava prevents falling"
			s.antiFireDesc = b
			b = "Special Jump"
			s.powerJump = b
			b = "Lets the player jump even in maps that don't support jumping, via an on-screen button"
			s.powerJumpDesc = b
			b = "Jump Power"
			s.powerJumpForce = b
			b = "Higher number = stronger upward jump"
			s.powerJumpForceDesc = b
			b = "Recording Mode"
			s.recordingMode = b
			b = "Hides all script buttons and features while recording"
			s.recordingModeDesc = b
			b = "Warning use everything carefully"
			s.warningText = b
			b = "Everything can get you banned if someone records"
			s.warningDesc = b
			b = "Script Settings"
			s.scriptSettings = b
			b = "Customize the script to your liking"
			s.scriptDesc = b
			b = "Config Manager"
			s.configManagerTitle = b
			b = "Save all your current settings under a custom name, or load/delete a previous config."
			s.configManagerDesc = b
			b = "Toggle UI"
			s.toggleUITitle = b
			b = "Click the button below or press the set key to show/hide the UI."
			s.toggleUIDesc = b
			b = "Toggle UI (Show / Hide)"
			s.toggleUIButton = b
			b = "Toggle UI Key"
			s.toggleUIKeyTitle = b
			b = "Default key to show/hide the UI"
			s.toggleUIKeyDesc = b
			o, b = 136, "Keybind Set"
			s.keybindSetTitle = b
			b = "Toggle UI key set to:"
			s.keybindSetDesc = b
			b = "Keybind Error"
			s.keybindErrorTitle = b
			b = "Unsupported key, try another one"
			s.keybindErrorDesc = b
			b = "Save Config"
			s.SAVE_CONFIG = b
			b = "Load Config"
			s.LOAD_CONFIG = b
			b = "Delete Config"
			s.DELETE_CONFIG = b
			b = "Select Theme"
			s.selectTheme = b
			b = "Close Script"
			s.closeScript = b
			b = "Invisible Settings"
			s.invisibleSettings = b
			b = "Teleport back on close"
			s.tpOnClose = b
			b = "Hide Real Body"
			s.hideRealBody = b
			b = "Noclip (Wall Hack)"
			s.noclipInvisible = b
			b = "Fly Mode"
			s.flyInvisible = b
			b = "Lock Camera Direction"
			s.lockCamera = b
			b = "Ghost Speed"
			s.ghostSpeed = b
			b = "Ghost Jump Power"
			s.ghostJump = b
			b = "Auto Backshot"
			s.autoBackshot = b
			b = "Automatically moves to the nearest downed player and stands next to them"
			s.autoBackshotDesc = b
			b = "Cypher"
			s.developerName = b
			b = "Roblox Script Developer"
			s.developerDesc = b
			b = "Join Discord Server"
			s.joinDiscord = b
			b = "Version 2.6.0"
			s.version = b
			b = "Contact Developer"
			s.contactDev = b
			b = "Update Log"
			s.mainFeaturesList = b
			b = "Latest Updates"
			s.updateLogRecent = b
			b = "Fixed Reach bug (sometimes stayed active after closing)\nFixed Auto Follow conflict with Shift Lock\nAdded Special Jump - jump even in maps that don't support it\nAdded Wall Hop - hop off walls"
			s.updateLogRecentDesc = b
			b = "Core Systems"
			s.updateLogCore = b
			b = "Full Config System (Save/Load/Delete + Auto-Load)\nComplete Auto Follow system update\nAdded Auto Hold and bomb delivery timer slider\nPerformance improvements to reduce lag"
			s.updateLogCoreDesc = b
			b = "Extra Features"
			s.updateLogExtra = b
			b = "Toggle UI Button + Keybind to open/close the UI\nAdded Reach with size control slider\nAdded Auto Grab Bomb and Auto Backshot\nRenamed ProXFeatures tab to Pro Futures"
			s.updateLogExtraDesc = b
			b = "Latest Updates:\n\n• Full Config System (Save/Load/Delete settings + Auto-Load)\n• Toggle UI Button + Keybind to open/close the UI\n• Removed buttons: Go Above Map, Go to Nearest Enemy, Update Script, FakeLag\n• Renamed ProXFeatures tab to \"Pro Futures\"\n• Performance improvements to reduce lag\n• Auto Follow system update\n• Added Reach toggle + size slider\n• Added Auto Grab Bomb\n• Added Auto Backshot\n• Bomb delivery timer slider\n• Added Auto Hold\n• General fixes to auto systems"
			s.mainFeaturesDesc = b
			b = "Official PhantomX Discord Server"
			s.discordServerTitle = b
			b = "• Members: {members}\n• Online: {online}\n\n━━━━━━━━━━━━━━━━━━━━\nUpdates • Support • Events"
			s.discordServerDesc = b
			b = "Copy Invite"
			s.copyInvite = b
			b = "Discord invite copied!"
			s.inviteCopied = b
			b = "Total Members"
			s.totalMembers = b
			b = "Online Now"
			s.onlineNow = b
			a = s
			r.English = a
			t = r
			t = {value = t}
			r = {value = r}
			r.value = fn_n({t})
			a = {value = a}
			d, a.value, u = "Select Language / اختر اللغة", fn_l(), {}
			u.Title = d
			d = "globe"
			u.Icon = d
			d = "Choose your preferred language:\n\nاختر لغتك المفضلة:"
			u.Content = d
			m, n, q = {}, "English 🇬🇧", {}
			q.Title = n
			n = "flag"
			q.Icon = n
			n = "Primary"
			q.Variant = n
			n = fn_o({c})
			q.Callback = n
			n, _, g = {}, "🇸🇦 العربية", q
			n.Title = _
			_ = "flag"
			n.Icon = _
			_ = "Secondary"
			n.Variant = _
			_ = fn_p({c})
			n.Callback = _
			q = n
			m[1], m[2] = g, q
			d = m
			u.Buttons = d
			s, b = c.value.Popup, c.value
		elseif o >= 165 and o <= 174 then
			o, c = 90, j
		elseif o == 175 then
			o, i, j = 243, print, "PhantomX On Top Forever"
		elseif o >= 176 and o <= 183 then
			r = "Arabic"
			o = (((e < l) and (153)) or (165))
		elseif o == 243 then
			o = 104
			i(j)
			i, j = pcall, fn_m()
		else
			break
		end
	end
	end
end

fn_q = function(up)
	return function()
	local aa, la, S, xa, v, na, g, ia, Ta, Ga, ya, Xa, A, c, _, wa, u, ab, Ha, a, h, T, p, f, w, H, Aa, U, m, X, jb, M, La, db, da, _a, Ua, hb, L, fa, Qa, ja, x, V, y, d, R, Va, Da, Ya, pa, ha, ta, Ba, Ca, sa, ba, qa, i, oa, O, r, ea, Ea, Ma, b, t, Ra, N, za, Ia, Ja, va, G, I, q, ib, ra, C, o, s, j, l, gb, _b, Pa, e, E, J, eb, Na, bb, Ka, W, Sa, D, n, ua, Oa, F, P, Q, Fa, Wa, K, fb, B, ga, ma, ca, Y, ka
	Ra = 72
	while true do
		if Ra == 2 then
			Va = Va(X)
			Ra, ka.IconColor = 98, Va
			ma, P = ma.Tab, ma
		elseif Ra == 3 then
			i = "Speed 1"
			Ra = (((P.value == i) and (174)) or (Ra + 92))
		elseif Ra == 4 then
			Ra, Ga = (Ra + 657), table
			b, Fa, Ga = Ga.insert, ya.name, Sa
		elseif Ra == 5 then
			Va = Va(X)
			ka.Title = Va
			Va = "move"
			ka.Icon = Va
			Ra, X = 64, Color3
			X, Va = "#8C7CFF", X.fromHex
		elseif Ra == 6 then
			Ra, ca = (3612 / Ra), identifyexecutor
		elseif Ra >= 7 and Ra <= 8 then
			ka = "الكل"
			Ra = (((Ha <= d) and (117)) or (48))
		elseif Ra == 9 then
			Ra, Q = 55, Q(ab, L)
			Q = {value = Q}
			I, ab = "ReplicatedStorage", game
			L, ab = ab, ab.GetService
		elseif Ra == 11 then
			Ra, Xa = 211, Xa(sa, Ia)
			Xa = {value = Xa}
			Na, sa = "Lighting", game
			sa, Ia = sa.GetService, sa
		elseif Ra >= 12 and Ra <= 17 then
			_a, ya = bb(W, s)
			s = _a
			Ra = (((s == nil) and (244)) or (4))
		elseif Ra == 18 then
			Ra, fb, c, Ya = (14814 / Ra), v.value.Character, K.value, v.value
		elseif Ra >= 19 and Ra <= 22 then
			Ra, Va = (Ra + 33), "أي ساحة"
		elseif Ra == 23 then
			Ra, ua = 186, "تعذر تحميل نظام الإعدادات"
		elseif Ra >= 24 and Ra <= 27 then
			X, Oa, fa = (ua .. ca), 220, 0
			Va.Title = X
			Ra, X = (731 - Ra), fn_Xb()
			Va.Callback = X
			P, ka = P.Button, P
		elseif Ra == 28 then
			ma = ma(P, ka)
			w.Visuals = ma
			Ra, ma, ka, Va, X = 212, Da.Main, {}, up[3].value, "other"
		elseif Ra >= 29 and Ra <= 32 then
			Ra, jb = (13804 / Ra), workspace
			za = jb.Arenas
			J, jb = za.ChildAdded, r.value
			za, J = J, J.Connect
		elseif Ra == 33 then
			ma = "موافق"
			Ra = (((Oa > fa) and (146)) or (117))
		elseif Ra >= 34 and Ra <= 37 then
			fb, oa, O, K, v, ga, D, c, aa = "Arena5ICED", "Arena2", {}, "Any Arena", "Arena5", "Arena1", "Arena3", "Arena6", "Arena4"
			O[1], O[2], O[3], O[4], O[5], O[6], O[7], O[8] = K, ga, oa, D, aa, v, c, fb
			y = O
			Ra = (((pa >= _) and (Ra + (-8))) or (218))
		elseif Ra >= 38 and Ra <= 39 then
			Ra, ca = (Ra + 19), "ساينابس"
		elseif Ra == 40 then
			ma = ma(P, ka)
			Ra, w.Movement = 52, ma
			Va, ma, ka, X = up[3].value, Da.Main, {}, "visuals"
		elseif Ra == 41 then
			w = w(ma)
			Ra, va.Title = 144, w
			w = true
			va.Opened = w
			Wa, ta = ea.value.Section, ea.value
		elseif Ra == 44 then
			da, R = da(R)
			E = (not da)
			Ra = ((E and 93) or 208)
		elseif Ra == 45 then
			fa, Oa, hb = 168, 213, _G
			hb, Ba = "Arabic", hb.SelectedLanguage
			ca = (Ba == hb)
			Ra = ((ca and (1755 / Ra)) or (58))
		elseif Ra == 46 then
			Va = Va(X)
			Ra, ka.IconColor = 28, Va
			P, ma = ma, ma.Tab
		elseif Ra >= 47 and Ra <= 48 then
			Ra, Va = (Ra + 171), "Script is running and ready!\nEnjoy our exclusive features 🚀"
		elseif Ra == 51 then
			w.Title, Oa, Ra, fa = ma, 78, 185, 252
			ma = "arrow-right"
			w.Icon = ma
			ma = "Primary"
			w.Variant = ma
			ma = fn_N()
			w.Callback = ma
			va = w
			ta[1] = va
			Wa = ta
			p.Buttons = Wa
			Da, ea = ea, ea.Popup
		elseif Ra == 52 then
			Va = Va(X)
			ka.Title = Va
			Va = "eye"
			Ra, ka.Icon = 46, Va
			X = Color3
			X, Va = "#B183FF", X.fromHex
		elseif Ra == 53 then
			Ra = ((Va and (Ra + 15)) or (170))
		elseif Ra == 55 then
			ab = ab(L, I)
			ab = {value = ab}
			q, Ra, L = "HttpService", 150, game
			I, L = L, L.GetService
		elseif Ra >= 56 and Ra <= 58 then
			Ra = ((ca and (26)) or (Ra + 50))
		elseif Ra == 59 then
			A = A(Q, ab)
			Ra, A = 9, {value = A}
			Q, L = game, "TeleportService"
			ab, Q = Q, Q.GetService
		elseif Ra == 62 then
			Ra, i = 83, "يحسب..."
		elseif Ra == 63 then
			Oa, fa = 214, 148
			Ra = ((y and (281 - Ra)) or (Ra + (-26)))
		elseif Ra == 64 then
			Ra, Va = 40, Va(X)
			ka.IconColor = Va
			ma, P = ma.Tab, ma
		elseif Ra == 65 then
			fa, Oa = 44, 76
			Ra = ((a and (Ra + 104)) or (13585 / Ra))
		elseif Ra == 66 then
			Ma, Ra, g, Ea = "ReachToggle", 312, va.ProXFeatures, {}
			Ea.Flag = Ma
			Ma, Pa = up[3].value, "reach"
		elseif Ra >= 67 and Ra <= 68 then
			Va = {value = Va}
			X = true
			X = {value = X}
			ua = false
			ua = {value = ua}
			ca = nil
			ca = {value = ca}
			Ba = nil
			Ba = {value = Ba}
			hb = nil
			hb = {value = hb}
			Ra, i = 474, fn_t({q})
			F = {value = F}
			F.value = fn_B({q})
			B = {value = B}
			B.value = fn_Ga({ca, Va, X})
			Ta = {value = Ta}
			Ta.value = fn_Ua({ca})
			ba = {value = ba}
			ba.value = fn_Rb({q})
			qa = {value = qa}
			qa.value = fn_rd()
			x = {value = x}
			x.value = fn_bb({q, ba})
			xa = {value = xa}
			xa.value = fn_J({x, qa, F})
			o = {value = o}
			o.value, Ca, Sa, wa = fn_Qb({hb, Xa, ab, ua}), va.Teleport, "AutoReadyToggle", {}
			wa.Flag = Sa
			bb, Sa = "autoReady", up[3].value
		elseif Ra == 69 then
			ma = ma(P, ka)
			w.Other = ma
			Va, X, Ra, ka, ma = up[3].value, "proXFeatures", 207, {}, Da.Main
		elseif Ra == 70 then
			Ra = ((ua and (Ra + 160)) or (259 - Ra))
		elseif Ra == 72 then
			Ra, da = 133, up[1].value
		elseif Ra >= 73 and Ra <= 76 then
			Ra, hb = 903, (i .. F)
			Ba.Title = hb
			hb = fn_Ob()
			Ba.Callback = hb
			ua, ca = ua.Button, ua
		elseif Ra == 77 then
			Wa = Wa(ta)
			p.Content = Wa
			w, ta, ka = {}, {}, _G
			P, ka = ka.SelectedLanguage, "Arabic"
			ma = (P == ka)
			Ra = ((ma and (33)) or 146)
		elseif Ra >= 78 and Ra <= 82 then
			Ra, F = (272 - Ra), "يحسب..."
		elseif Ra == 83 then
			Ra = ((i and (320 - Ra)) or (281 - Ra))
		elseif Ra == 84 then
			ka = P
			Ra = (((Oa <= fa) and (184)) or (237))
		elseif Ra == 85 then
			P = "عدوى"
			Ra = (((Oa > fa) and (Ra + 45)) or (132))
		elseif Ra == 86 then
			E(Xa, sa)
			E, Ra, sa = game, 87, "Players"
			E, Xa = E.GetService, E
		elseif Ra == 87 then
			E = E(Xa, sa)
			E = {value = E}
			Ra, Ia, Xa = 11, "RunService", game
			sa, Xa = Xa, Xa.GetService
		elseif Ra == 93 then
			sa, Ra, Ia, E = {}, 152, "Error", up[2].value
			sa.Title = Ia
			Ia = "Failed to load UI"
			sa.Content = Ia
			Ia = 3
			sa.Duration = Ia
			Xa, E = E, E.Notify
		elseif Ra == 94 then
			Ra, ua = 176, "Failed to load Config System"
		elseif Ra == 95 then
			i, Ra, F = Ba.value, (41705 / Ra), q.value.Character
		elseif Ra == 98 then
			Ra, ma = 5, ma(P, ka)
			w.Teleport = ma
			X, ka, ma, Va = "movement", {}, Da.Main, up[3].value
		elseif Ra == 99 then
			Ma, Pa = g(_b, Ea)
			Ea = Ma
			Ra = (((Ea == nil) and (66)) or (226 - Ra))
		elseif Ra == 100 then
			ea(Da, p)
			Wa, ea, p = "PhantomX | TBD", up[2].value, {}
			p.Title = Wa
			Ra, Wa = 105, "rbxassetid://112352744088491"
			p.Icon = Wa
			Wa = "By_Cypher"
			p.Author = Wa
			Wa = "PhantomXPro"
			p.Folder = Wa
			ta = UDim2
			ta, va, Wa = 880, 620, ta.fromOffset
		elseif Ra == 101 then
			Ra, ia, ja = 502, fn_nd({eb, gb, e}), Pa.CharacterAdded
			Ua, ja = ja, ja.Connect
		elseif Ra == 105 then
			Wa = Wa(ta, va)
			p.Size = Wa
			Wa = "Indigo"
			p.Theme = Wa
			Wa = "rbxassetid://5859552536"
			p.Background = Wa
			Wa = 0.6
			p.BackgroundImageTransparency = Wa
			Wa = true
			p.Transparent = Wa
			va, ta = Wa, {}
			Ra, ta.Enabled = 213, va
			va = false
			ta.Anonymous = va
			va = fn_dc({cb[2], cb[3], q})
			ta.Callback = va
			Wa = ta
			p.User = Wa
			Wa = 220
			p.SideBarWidth = Wa
			Wa = true
			p.ScrollBarEnabled = Wa
			Da, ea = ea, ea.CreateWindow
		elseif Ra == 106 then
			Va, ka = {}, P.Setup
			Ra, Va.Window = 572, ea.value
			X = va.Config
			Va.ConfigTab = X
			Va.CfgElements = w.value
			X = up[3].value
			Va.T = X
			X = up[2].value
			Va.WindUI = X
			ua = _G
			X = ua.SelectedLanguage
			Va.SelectedLanguage = X
			X = "PhantomX"
			Va.DefaultConfigName = X
		elseif Ra >= 107 and Ra <= 109 then
			ca = "Synapse"
			Ra = (((Oa < fa) and (Ra + (-23))) or (2808 / Ra))
		elseif Ra == 110 then
			Ra, Va = 190, "السكربت شغّال وجاهز للاستخدام!\nتمتع بمميزاتنا الحصرية 🚀"
		elseif Ra >= 111 and Ra <= 112 then
			y, K, O = {}, "فريق", "عدوى"
			y[1], y[2] = O, K
			a = y
			Ra = (((N >= n) and (72)) or (177 - Ra))
		elseif Ra == 113 then
			Ra, Va = 69, Va(X)
			ka.IconColor = Va
			ma, P = ma.Tab, ma
		elseif Ra == 114 then
			ka = {value = ka}
			ua = _G
			ua, X = "Arabic", ua.SelectedLanguage
			Va = (X == ua)
			Ra = ((Va and (Ra + (-94))) or (Ra + (-61)))
		elseif Ra == 115 then
			I = I(q, ea)
			q = E.value.LocalPlayer
			q = {value = q}
			ea, p, Wa = up[2].value, {}, "PhantomXPro | TBD"
			p.Title = Wa
			Ra, Wa = 77, "crown"
			p.Icon = Wa
			Wa, ta = up[3].value, "warning"
		elseif Ra >= 117 and Ra <= 119 then
			Ha, d = 47, 105
			Ra = ((ka and (13338 / Ra)) or (135))
		elseif Ra == 120 then
			P = "Infection"
			Ra = (((N >= n) and (158)) or (Ra + 99))
		elseif Ra == 121 then
			hb = " يوم"
			Ra = (((Oa < fa) and (292 - Ra)) or (108))
		elseif Ra == 122 then
			Ra, ma = 178, ma(P, ka)
			w.Info = ma
			ma, X, Va, ka = Da.Main, "teleport", up[3].value, {}
		elseif Ra >= 123 and Ra <= 126 then
			F = task
			Ra, i, F = 495, F.wait, 1
		elseif Ra == 127 then
			Ra = (((Pa ~= q.value) and (101)) or (226 - Ra))
		elseif Ra == 128 then
			Ra = (657 - Ra)
			ka(Va, X)
			ca, X, ka, ua = "changeLanguage", {}, va.Config, up[3].value
		elseif Ra >= 129 and Ra <= 130 then
			Oa, fa = 207, 247
			Ra = ((P and (20540 / Ra)) or (250 - Ra))
		elseif Ra == 131 then
			Ra, b = (1104 - Ra), b(Ga)
			ya.Title = b
			Ga, b = "skinChangerDesc", up[3].value
		elseif Ra == 132 then
			X, ka, ua = {}, va.Config, ""
			Ra, X.Title = (Ra + (-4)), ua
			Va, ka = ka, ka.Divider
		elseif Ra == 133 then
			Ra = 44
			da()
			da, R = pcall, fn_cc()
		elseif Ra == 134 then
			Y = Y(h, a)
			w.value.SkinChangerNameInput = Y
			a, y, Ra, O, Y = {}, up[3].value, (56950 / Ra), "changeSkin", va.Other
		elseif Ra == 135 then
			ka = "Everyone"
			Ra = (((Oa >= fa) and (33)) or (15390 / Ra))
		elseif Ra == 136 then
			Ra, hb = 201, " day"
		elseif Ra == 137 then
			gb = gb(T)
			eb.Title = gb
			Ra, T, gb = 488, "strafeAmplitudeDesc", up[3].value
		elseif Ra == 139 then
			Wa = Wa(ta)
			p.Content = Wa
			ta, P, w, Ra, ma = {}, "copyLink", {}, 246, up[3].value
		elseif Ra == 140 then
			gb = gb(T)
			eb.Value = gb
			gb = "xlarge"
			eb.Size = gb
			Ra, gb = (Ra + 118), fn_Dc({Va, cb[2], cb[3]})
			eb.Callback = gb
			G, la = la, la.Input
		elseif Ra >= 141 and Ra <= 143 then
			c, K, aa, ga, oa, v, D, fb, O = "Arena6", "أي ساحة", "Arena4", "Arena1", "Arena2", "Arena5", "Arena3", "Arena5ICED", {}
			O[1], O[2], O[3], O[4], O[5], O[6], O[7], O[8] = K, ga, oa, D, aa, v, c, fb
			y = O
			Ra = (((Oa <= fa) and (28171 / Ra)) or (63))
		elseif Ra == 144 then
			Wa = Wa(ta, va)
			p.Settings = Wa
			Wa, Ra, Da = {}, 240, p
			p = Wa
			p = {value = p}
			Wa = false
			Wa = {value = Wa}
			ta = {value = ta}
			w, ta.value, Va, ma, X, ka = {}, fn_Va({p, Wa}), up[3].value, Da.Main, "info", {}
		elseif Ra == 146 then
			Ra = ((ma and (51)) or 224)
		elseif Ra >= 147 and Ra <= 148 then
			Ra, F = (77700 / Ra), F(B)
			i.Desc = F
			F = false
			i.Value = F
			F = "xlarge"
			i.Size = F
			F = fn_Pb({ta, ca})
			i.Callback = F
			hb, Ba = Ba, Ba.Toggle
		elseif Ra == 149 then
			la = la(G)
			ib.Value = la
			la = "xlarge"
			ib.Size = la
			la = fn_Nb({c, cb[2], cb[3]})
			Ra, ib.Callback = (135441 / Ra), la
			M, Qa = M.Input, M
		elseif Ra == 150 then
			L = L(I, q)
			L = {value = L}
			ea, I = "PathfindingService", game
			Ra, I, q = 115, I.GetService, I
		elseif Ra == 151 then
			D = D(aa)
			oa.Title = D
			D = m.value.hideBody
			Ra, oa.Value = (912 - Ra), D
			D = "xlarge"
			oa.Size = D
			D = fn_lb({m})
			oa.Callback = D
			K, ga = K.Toggle, K
		elseif Ra == 152 then
			E(Xa, sa)
			return
		elseif Ra == 157 then
			Va = Va(X)
			Ra, ka.IconColor = 122, Va
			ma, P = ma.Tab, ma
		elseif Ra == 158 then
			n, N = 225, 98
			P = {value = P}
			X = _G
			Va, X = X.SelectedLanguage, "Arabic"
			ka = (Va == X)
			Ra = ((ka and (7)) or (117))
		elseif Ra == 159 then
			X, ka, Ba = {}, va.Config, _G
			ca, Ba = Ba.SelectedLanguage, "Arabic"
			ua = (ca == Ba)
			Ra = ((ua and (182 - Ra)) or (345 - Ra))
		elseif Ra >= 160 and Ra <= 161 then
			ka(Va, X)
			Ra, X, ka, ua = 538, {}, va.Config, ""
			X.Title = ua
			Va, ka = ka, ka.Divider
		elseif Ra == 162 then
			oa(D, aa)
			ma = _G
			ka = ma
			P = ka.AutoSettings
			Ra = ((P and (Ra + 54)) or (245))
		elseif Ra >= 163 and Ra <= 165 then
			ca(Ba)
			Ra, ca = 292, 0
			ca = {value = ca}
			Ba = tick
		elseif Ra >= 166 and Ra <= 167 then
			aa, v = ga(oa, D)
			D = aa
			Ra = (((D == nil) and (37516 / Ra)) or (205))
		elseif Ra == 168 then
			Ra, Na = 59, Na(A, Q)
			Na = {value = Na}
			A, ab = game, "Stats"
			Q, A = A, A.GetService
		elseif Ra == 169 then
			N, K, y, ga, n = 70, {}, va.Teleport, "JoinMethodDropdown", 156
			K.Flag = ga
			Ra, ga, oa = (989 - Ra), up[3].value, "joinMethod"
		elseif Ra == 170 then
			Ra, Va = (11560 / Ra), "Any Arena"
		elseif Ra == 171 then
			Oa, fa = 126, 164
			Ra = ((hb and (201)) or (Ra + (-35)))
		elseif Ra == 172 then
			o = o(Ca)
			xa.Title = o
			o = ""
			Ra, xa.Desc = (Ra + 806), o
			o = "music"
			xa.Image = o
			o = 28
			xa.ImageSize = o
			Ca = Color3
			o, m, Ca = Ca.fromRGB, 50, 255
			wa = m
		elseif Ra == 173 then
			Wa = Wa(ta, va)
			Ra, p.Main = 41, Wa
			va, w, ma = {}, up[3].value, "settings"
		elseif Ra == 174 then
			F, Ra, i = q.value.Character, (Ra + 161), ca.value
		elseif Ra >= 175 and Ra <= 177 then
			X.Title = ua
			Ba = _G
			Ba, ca = "Arabic", Ba.SelectedLanguage
			ua = (ca == Ba)
			Ra = ((ua and (Ra + 34)) or (246 - Ra))
		elseif Ra == 178 then
			Va = Va(X)
			Ra, ka.Title = 2, Va
			Va = "navigation"
			ka.Icon = Va
			X = Color3
			Va, X = X.fromHex, "#7C9CFF"
		elseif Ra == 181 then
			Ra, J, r = 380, q.value.Character, Ya
		elseif Ra == 183 then
			w = w(ma)
			va.Title = w
			w = true
			va.Opened = w
			Ra, Wa, ta = 173, ea.value.Section, ea.value
		elseif Ra == 184 then
			Ra = ((ka and (106)) or (159))
		elseif Ra == 185 then
			Ra = 202
			ea(Da, p)
			Da = task
			ea, Da = Da.wait, 5
		elseif Ra == 186 then
			Ra = ((ua and (Ra + (-10))) or (Ra + (-92)))
		elseif Ra >= 187 and Ra <= 188 then
			Ra = 391
			ka(Va, X)
			ka, ua, ca, X = va.Config, up[3].value, "closeScript", {}
		elseif Ra == 189 then
			Ra, ua = 230, "Check your internet connection and try again"
		elseif Ra == 190 then
			Ra = ((Va and (219)) or (48))
		elseif Ra >= 191 and Ra <= 192 then
			Ra = ((F and (267 - Ra)) or (42240 / Ra))
		elseif Ra >= 193 and Ra <= 194 then
			_a(ya, b)
			Ra, _a = (1126 - Ra), {value = _a}
			_a.value = fn_jc()
			ya = {value = ya}
			ya.value = fn_ud({_a})
			b = {value = b}
			b.value = fn_ia({_a})
			Ga = {value = Ga}
			Ga.value = fn_Bc({q, ba})
			Fa = {value = Fa}
			Fa.value = fn_td({_a})
			V = {value = V}
			V.value = fn_Ia({ya, Fa})
			l = {value = l}
			l.value = fn_rc({w})
			u = {value = u}
			u.value = fn_ta({q})
			La = {value = La}
			a, Y, La.value, y = {}, va.Teleport, fn_fc({bb, Ga, Sa, Xa, s, V, x, u, W, l, wa}), "AutoStreakToggle"
			a.Flag = y
			O, y = "autoStreak", up[3].value
		elseif Ra == 195 then
			G = G(eb)
			la.Title = G
			G, Ra, eb = up[3].value, 524, "autoHoldDesc"
		elseif Ra == 196 then
			oa = oa(D)
			Ra, ga.Desc = 894, oa
			oa = true
			ga.Value = oa
			oa = "xlarge"
			ga.Size = oa
			oa = fn_ka({X, B, Ta})
			ga.Callback = oa
			K, O = O, O.Toggle
		elseif Ra == 197 then
			J = {value = J}
			J.value = fn_Jc({Na, ua})
			za = {value = za}
			za.value = fn_vb({q})
			Ra, jb = 601, {value = jb}
			jb.value = fn_Sd({o, F, wa, Sa, m, Na, bb, B, Ca, Ia, Ba, xa})
			M = {value = M}
			M.value, la, Qa = fn_Wa({Ba, B, Sa, jb, m, F, wa, Ca, o, xa}), fn_ad({ya, Va, F, za, P, aa, x, v, D, Ta, Ga, r, V, ba, Ba, J, La, xa, l, ka, Fa, W, i, ma, hb, ua, oa, q, Y, B, ca}), Xa.value.RenderStepped
			Qa, ib = Qa.Connect, Qa
		elseif Ra == 198 then
			Ra, i = 237, "calculating..."
		elseif Ra == 199 then
			Ra, ga = 1000, ga()
			K.Values = ga
			oa = i
		elseif Ra >= 200 and Ra <= 201 then
			ca = (Ba .. hb)
			X = (ua .. ca)
			Ra, Va.Title = 756, X
			X = fn__c()
			Va.Callback = X
			ka, P = P, P.Button
		elseif Ra == 202 then
			Ra = 214
			ea(Da)
			ea, Wa, ta, p = up[2].value, up[3].value, "discord", {}
		elseif Ra == 205 then
			v = {value = v}
			c = v.value.Character
			Ra = ((c and (3690 / Ra)) or (46740 / Ra))
		elseif Ra == 207 then
			Va = Va(X)
			ka.Title = Va
			Ra, Va = 975, "zap"
			ka.Icon = Va
			X = Color3
			Va, X = X.fromHex, "#FF5A7A"
		elseif Ra == 208 then
			N, n, up[2].value, Ra, fa, Oa = 92, 18, R, 86, 131, 147
			E, Xa = up[2].value, 0.1
			E.TransparencyValue = Xa
			Xa, E, sa = E, E.SetTheme, "Indigo"
		elseif Ra == 209 then
			O, K, y = "Infection", "Team", {}
			y[1], y[2] = O, K
			a = y
			Ra = (((Ha <= d) and (169)) or (11077 / Ra))
		elseif Ra == 210 then
			Ra, ua = 70, "تأكد من اتصالك بالإنترنت وحاول مرة أخرى"
		elseif Ra == 211 then
			sa = sa(Ia, Na)
			sa = {value = sa}
			A, Ia = "TweenService", game
			Ra, Na, Ia = 221, Ia, Ia.GetService
		elseif Ra == 212 then
			Ra, Va = 113, Va(X)
			ka.Title = Va
			Va = "box"
			ka.Icon = Va
			X = Color3
			Va, X = X.fromHex, "#FFB35A"
		elseif Ra == 213 then
			ea = ea(Da, p)
			Ra, ea = 183, {value = ea}
			p, w, va, ma = {}, up[3].value, {}, "mainFeatures"
		elseif Ra == 214 then
			Wa = Wa(ta)
			p.Title = Wa
			Wa = "message-circle"
			p.Icon = Wa
			Ra, ta, Wa = 139, "discordContent", up[3].value
		elseif Ra >= 215 and Ra <= 216 then
			ma.AutoSettings, d, Ha, _, pa = P, 136, 5, 105, 153
			ka = _G
			P = ka.AutoSettings
			ma = P.STRAFE_DISTANCE
			ma = {value = ma}
			Va = ka
			ka = Va.AutoSettings
			P = ka.STRAFE_AMPLITUDE
			P = {value = P}
			X = Va
			Va = X.AutoSettings
			ka = Va.STRAFE_SPEED
			ka = {value = ka}
			Ra, ka[2] = 509, ka
			ua = X
			X = ua.AutoSettings
			Va = X.FOLLOW_DURATION
			Va = {value = Va}
			ca = ua
			ua = ca.AutoSettings
			X = ua.MIN_DIST
			X = {value = X}
			Ba = ca
			ca = Ba.AutoSettings
			ua = ca.ROTATION_SPEED
			ua = {value = ua}
			hb = Ba
			Ba = hb.AutoSettings
			ca = Ba.ADHESION_FORCE
			ca = {value = ca}
			Ba = false
			Ba = {value = Ba}
			hb = 0
			hb = {value = hb}
			i = nil
			i = {value = i}
			F = nil
			F = {value = F}
			B = false
			B = {value = B}
			Ta = 0
			Ta = {value = Ta}
			ba = false
			ba = {value = ba}
			x = {}
			qa = x
			qa = {value = qa}
			x = false
			x = {value = x}
			xa = false
			xa = {value = xa}
			o = nil
			o = {value = o}
			Ca = nil
			Ca = {value = Ca}
			m = nil
			m = {value = m}
			wa = nil
			wa = {value = wa}
			bb = UDim2
			bb, W, Sa = 0, 30, bb.new
			_a, s = W, bb
		elseif Ra == 217 then
			b = b(Ga)
			ya.Title = b
			Ra, b, Ga = (Ra + 107), up[3].value, "selectDanceDesc"
		elseif Ra == 218 then
			y = {value = y}
			Ra, y[2] = (789 - Ra), y
			oa, ga, O = "SelectArenaDropdown", {}, va.Teleport
			ga.Flag = oa
			oa, D = up[3].value, "selectArena"
		elseif Ra == 219 then
			ka.Content = Va
			Va = 6
			ka.Duration = Va
			Ra, P, ma = 1621, ma, ma.Notify
		elseif Ra == 220 then
			Ra, F = (Ra + (-145)), "calculating..."
		elseif Ra == 221 then
			Ia = Ia(Na, A)
			Ia = {value = Ia}
			Na, Ra, Q = game, 168, "UserInputService"
			Na, A = Na.GetService, Na
		elseif Ra == 222 then
			ua = ua(ca)
			Ra, X.Color = 492, ua
			ka, Va = ka.Paragraph, ka
		elseif Ra == 223 then
			Ra, _b = (Ra + 88), pack(_b(Ea))
		elseif Ra == 224 then
			Ra, ma = 51, "OK"
		elseif Ra >= 225 and Ra <= 226 then
			Ra, n, ga, N, D = (101926 / Ra), 191, E.value.PlayerAdded, 78, fn_H({K})
			oa, ga = ga, ga.Connect
		elseif Ra == 227 then
			fb = fb(Ya)
			c.Desc = fb
			fb = false
			c.Value = fb
			fb = "xlarge"
			Ra, c.Size = (98291 / Ra), fb
			fb = fn_ga({ua, La, F, cb[2], i, hb})
			c.Callback = fb
			v, aa = aa, aa.Toggle
		elseif Ra == 228 then
			c, Ya = v.value.CharacterAdded, fn_md({K, v})
			Ra, fb, c = (Ra + 164), c, c.Connect
		elseif Ra == 229 then
			y = y(O)
			a.Desc = y
			Ra, y = 485, "rotate-ccw"
			a.Icon = y
			y = "xlarge"
			a.Size = y
			y = fn_Id({b, La, cb[2], ya, cb[3]})
			a.Callback = y
			Y, h = Y.Button, Y
		elseif Ra == 230 then
			Ra, X.Desc = 1385, ua
			ua = "alert-triangle"
			X.Image = ua
			ua = 24
			X.ImageSize = ua
			ka, Va = ka.Paragraph, ka
		elseif Ra >= 231 and Ra <= 235 then
			Va(X, ua)
			ua, Ba, Va, Ra, hb = {}, up[3].value, va.Info, (Ra + 740), "players"
		elseif Ra == 236 then
			Ra, Va = (147500 / Ra), Va(X)
			ka.Title = Va
			Va, X = up[3].value, "autoJoinDesc"
		elseif Ra == 237 then
			d, Ra, Ba, Ha = 126, (105465 / Ra), (hb .. i), 39
			ca.Title = Ba
			Ba = fn_Mc()
			ca.Callback = Ba
			X, ua = X.Button, X
		elseif Ra == 238 then
			r, za = q.value.CharacterAdded, Ya
			J, Ra, r = r, 970, r.Connect
		elseif Ra == 239 then
			Oa, Ta, fa, i, B = 98, "SpeedTypeDropdown", 116, va.Movement, {}
			Ra, B.Flag = (Ra + 636), Ta
			ba, Ta = "speedType", up[3].value
		elseif Ra == 240 then
			Ra, Va = 157, Va(X)
			ka.Title = Va
			Va = "info"
			ka.Icon = Va
			X = Color3
			Va, X = X.fromHex, "#5AD1FF"
		elseif Ra >= 241 and Ra <= 244 then
			bb = {value = bb}
			bb.value = fn_Ha({q, m, x, Ca})
			Ra, W = 364, {value = W}
			s, b, ya, W.value = va.Other, "EnableDanceButtonToggle", {}, fn_Gc({xa, qa, bb, o})
			ya.Flag = b
			b, Ga = up[3].value, "enableDanceButton"
		elseif Ra == 245 then
			ka, Va = {}, 7
			ka.STRAFE_DISTANCE = Va
			Va = 1.1
			ka.STRAFE_AMPLITUDE = Va
			Va = 16
			ka.STRAFE_SPEED = Va
			Va = 8
			ka.FOLLOW_DURATION = Va
			Ra, Va = (Ra + (-29)), 2
			ka.MIN_DIST = Va
			Va = 0.42
			ka.ROTATION_SPEED = Va
			Va = 3
			ka.ADHESION_FORCE = Va
			P = ka
		elseif Ra == 246 then
			ma = ma(P)
			w.Title = ma
			ma = "copy"
			w.Icon = ma
			ma = "Primary"
			w.Variant = ma
			ma = fn_Vc({cb[2], cb[3]})
			Ra, w.Callback = 100, ma
			va = w
			ta[1] = va
			Wa = ta
			p.Buttons = Wa
			Da, ea = ea, ea.Popup
		elseif Ra == 248 then
			eb = eb(gb, T, f)
			G.HumanoidRootPart = eb
			la = G
			la = {value = la}
			gb, eb = 1, {}
			eb.HBS = gb
			gb = 0
			eb.VTr = gb
			gb = 1
			eb.HTr = gb
			gb = true
			eb.Msl = gb
			gb = false
			eb.CC = gb
			gb = true
			eb.ANC = gb
			gb = "FFACharacters"
			eb.CG = gb
			G = eb
			G = {value = G}
			eb = false
			eb = {value = eb}
			gb = 0
			gb = {value = gb}
			f = {}
			T = f
			T = {value = T}
			f = nil
			f = {value = f}
			ra = {value = ra}
			ra.value = fn_db()
			H = {value = H}
			H.value = fn_Ib({G})
			Aa = {value = Aa}
			Aa.value = fn_Nc()
			ha = {value = ha}
			ha.value = fn_Tc({G})
			S = {value = S}
			S.value = fn_xb()
			t = {value = t}
			t.value = fn__a({la, ra, S, G, ha, Aa})
			na = {value = na}
			na.value = fn_nb({Qa, la, ib, G, t, H})
			e = {value = e}
			e.value, C = fn_Xc({Qa, la, ib}), {}
			U = C
			U = {value = U}
			Ra, U[2] = (1222 - Ra), U
			C = {value = C}
			C.value = fn_Fd({q, T, na, eb, U, gb, e})
			Ka = {value = Ka}
			Ja, Ka.value = nil, fn_Ea()
			Ja = {value = Ja}
			db = {value = db}
			db.value = fn_zd({T, gb, Ja, E, f, eb, Xa, ib, Ka, q, C, t})
			j = {value = j}
			g, Ea, j.value = E.value.PlayerAdded, fn_sa({q, e, gb, eb}), fn_mc({E, q, e})
			_b, g = g, g.Connect
		elseif Ra == 249 then
			Qa = Qa(ib, la)
			w.value.AutoHoldTimerInput = Qa
			Qa, la, G = va.Movement, {}, "AutoHoldDistanceInput"
			la.Flag = G
			G, Ra, eb = up[3].value, (Ra + 706), "autoHoldDistance"
		elseif Ra == 250 then
			la = la(G, eb)
			Ra, w.value.AdhesionForceInput = (Ra + 715), la
			gb, la, eb = "ReactionDelaySlider", va.Movement, {}
			eb.Flag = gb
			T, gb = "reactionDelay", up[3].value
		elseif Ra == 251 then
			Ra, Va = 455, Va(X)
			ka.Title = Va
			Va = "user"
			ka.Icon = Va
			X = Color3
			Va, X = X.fromHex, "#FFD65A"
		elseif Ra == 252 then
			y = y(O)
			a.Title = y
			y, Ra, O = up[3].value, 229, "resetSkinDesc"
		elseif Ra >= 253 and Ra <= 254 then
			_, pa = 177, 94
			Ra = ((ca and (6604 / Ra)) or (45))
		elseif Ra == 255 then
			ga, oa, D = ga(unpack(oa))
			ga, oa, D = iter(ga, oa, D)
			aa, v = ga(oa, D)
			D = aa
			Ra = (((D == nil) and (226)) or (205))
		elseif Ra == 256 then
			K = K(ga, oa)
			w.value.NoclipInvisibleToggle = K
			D, oa, K = "FlyInvisibleToggle", {}, va.Movement
			oa.Flag = D
			D, Ra, aa = up[3].value, (115200 / Ra), "flyInvisible"
		elseif Ra == 257 then
			gb = gb(T)
			eb.Desc = gb
			gb = "info"
			eb.Image = gb
			gb = 28
			Ra, eb.ImageSize = 573, gb
			T = Color3
			gb, T, ra, f = T.fromRGB, 255, 0, 165
		elseif Ra == 258 then
			Ra, la = 621, la(G, eb)
			w.value.FollowDurationInput = la
			eb, gb, la = {}, "MinDistanceInput", va.Movement
			eb.Flag = gb
			T, gb = "minDistance", up[3].value
		elseif Ra == 259 then
			ma(P, ka)
			ma = false
			ma = {value = ma}
			ka = {}
			P = ka
			P = {value = P}
			Va = {}
			ka = Va
			ka = {value = ka}
			Va = {value = Va}
			Va.value = fn_Ac({ka})
			X = {value = X}
			Ba, ua, X.value, hb = {}, va.ProXFeatures, fn_Ud({ea, Va, ka}), "RecordingModeToggle"
			Ba.Flag = hb
			i, Ra, hb = "recordingMode", 389, up[3].value
		elseif Ra >= 260 and Ra <= 263 then
			xa = xa(o)
			x.Title = xa
			xa = "50"
			Ra, x.Value = 441, xa
			xa = "xlarge"
			x.Size = xa
			xa = fn_Sa({F})
			x.Callback = xa
			qa, ba = ba, ba.Input
		elseif Ra == 264 then
			g = g(_b, Ea)
			w.value.ReachToggle = g
			g, Ea, Ma = va.ProXFeatures, {}, "ReachLevelSlider"
			Ea.Flag = Ma
			Ma, Ra, Pa = up[3].value, (207240 / Ra), "reachLevel"
		elseif Ra >= 265 and Ra <= 271 then
			fb = fb(Ya)
			c.Desc = fb
			fb = 1
			c.Step = fb
			r, Ya = fb, {}
			Ya.Min = r
			Ra, r = (601 - Ra), 10
			Ya.Max = r
			r = 5
			Ya.Default = r
			fb = Ya
			c.Value = fb
			fb = "xlarge"
			c.Size = fb
			fb = fn_ha({V})
			c.Callback = fb
			v, aa = aa, aa.Slider
		elseif Ra >= 272 and Ra <= 274 then
			Ra, y = (Ra + 315), y(O)
			a.Desc = y
			y = "user-check"
			a.Icon = y
			y = "xlarge"
			a.Size = y
			y = fn_z({_a, La})
			a.Callback = y
			Y, h = Y.Button, Y
		elseif Ra == 275 then
			ua = ua(ca, Ba)
			w.value.RecordingModeToggle = ua
			Ba, ua, Ra, hb = {}, va.ProXFeatures, (Ra + 631), ""
			Ba.Title = hb
			ca, ua = ua, ua.Divider
		elseif Ra >= 276 and Ra <= 278 then
			i = i(F)
			Ta = _G
			Ta, B = "Arabic", Ta.SelectedLanguage
			F = (B == Ta)
			Ra = ((F and (Ra + (-197))) or (192))
		elseif Ra == 279 then
			K = K(ga, oa)
			w.value.LockCameraToggle = K
			Ra, oa, D, K = 692, {}, "GhostSpeedInput", va.Movement
			oa.Flag = D
			aa, D = "ghostSpeed", up[3].value
		elseif Ra == 280 then
			m(wa, Sa)
			Ra, W, Sa, bb, m = (Ra + 691), "invisibleMode", {}, up[3].value, va.Movement
		elseif Ra >= 281 and Ra <= 283 then
			Ta = Ta(ba)
			Ra, B.Title = (1118 - Ra), Ta
			ba, Ta = "flightDesc", up[3].value
		elseif Ra >= 284 and Ra <= 285 then
			o = o(Ca)
			Ra, xa.Title = 869, o
			o, Ca = up[3].value, "korbloxDesc"
		elseif Ra == 286 then
			ua = ua(ca)
			X.Color = ua
			Ra, ka, Va = 814, ka.Paragraph, ka
		elseif Ra == 287 then
			ma = ma(P, ka)
			w.value.UIToggleKeybind = ma
			ma, Ra, ka, Va = va.Config, 438, {}, ""
			ka.Title = Va
			ma, P = ma.Divider, ma
		elseif Ra == 288 then
			Va = Va(X)
			ka.Desc = Va
			Va = "save"
			Ra, ka.Image = 958, Va
			Va = 28
			ka.ImageSize = Va
			ma, P = ma.Paragraph, ma
		elseif Ra == 289 then
			bb = bb(W)
			Sa.Title = bb
			bb, Ra, W = up[3].value, (1298 - Ra), "wallHopDesc"
		elseif Ra == 290 then
			Ra, Qa = 394, Qa(ib, la)
			w.value.AutoFollowToggle = Qa
			la, eb, G, Qa = {}, "resetAutoFollow", up[3].value, va.Movement
		elseif Ra == 291 then
			i = i(F)
			hb = (#i)
			ca = (Ba .. hb)
			ua.Title = ca
			ca = fn_Gd()
			Ra, ua.Callback = (721 - Ra), ca
			Va, X = Va.Button, Va
		elseif Ra >= 292 and Ra <= 294 then
			Ba = Ba()
			Ba = {value = Ba}
			Ra, Ba[2] = 613, Ba
			hb, F = Xa.value.RenderStepped, fn_Lb({ca, Ba, cb[3], X})
			i, hb = hb, hb.Connect
		elseif Ra == 295 then
			Ra, G = (1151 - Ra), G(eb)
			la.Title = G
			eb, G = "autoFollowDesc", up[3].value
		elseif Ra == 296 then
			i = i(F)
			hb.Title = i
			i = fn_va({cb[2], cb[3], Q, q})
			Ra, hb.Callback = 982, i
			ca, Ba = ca.Button, ca
		elseif Ra >= 297 and Ra <= 298 then
			fb = fb(Ya)
			c.Desc = fb
			Ra, fb = 407, false
			c.Value = fb
			fb = "xlarge"
			c.Size = fb
			fb = fn_Y({Fa})
			c.Callback = fb
			aa, v = aa.Toggle, aa
		elseif Ra >= 299 and Ra <= 300 then
			y = y(O, K)
			w.value.TargetPlayerDropdown = y
			K = _G
			K, O = "Arabic", K.SelectedLanguage
			y = (O == K)
			Ra = ((y and (443 - Ra)) or (63))
		elseif Ra >= 301 and Ra <= 302 then
			Fa = Fa(V)
			Ga.name = Fa
			Ra, Fa = 672, "129423131"
			Ga.id = Fa
			Fa, V, b, l = {}, up[3].value, Ga, "cheer"
		elseif Ra >= 303 and Ra <= 305 then
			Ra, eb = 853, eb(gb, T, f)
			G["Right Leg"] = eb
			gb = Vector3
			eb, T, gb = gb.new, 2, 1
			f = gb
		elseif Ra >= 306 and Ra <= 310 then
			Ra, W = 637, W(s)
			bb.Title = W
			W, s = up[3].value, "antiAfkDesc"
		elseif Ra == 311 then
			g, _b, Ea = g(unpack(_b))
			g, _b, Ea = iter(g, _b, Ea)
			Ma, Pa = g(_b, Ea)
			Ea = Ma
			Ra = (((Ea == nil) and (20526 / Ra)) or (39497 / Ra))
		elseif Ra == 312 then
			Ma = Ma(Pa)
			Ra, Ea.Title = (1322 - Ra), Ma
			Ma, Pa = up[3].value, "reachDesc"
		elseif Ra == 313 then
			J = J(za, jb)
			Ra = ((J and (342 - Ra)) or (Ra + (-116)))
		elseif Ra == 314 then
			Ra, la = (1105 - Ra), la(G, eb)
			w.value.StrafeAmplitudeInput = la
			gb, eb, la = "StrafeSpeedInput", {}, va.Movement
			eb.Flag = gb
			T, gb = "strafeSpeed", up[3].value
		elseif Ra == 315 then
			Ra = 629
			O(K)
			oa, ga, D, O = up[3].value, {}, "teleportTools", va.Teleport
		elseif Ra >= 316 and Ra <= 319 then
			Ra, eb = (1143 - Ra), eb(gb, T, f)
			G.Head = eb
			gb = Vector3
			eb, gb = gb.new, 2
			T, f = gb, 1
		elseif Ra == 320 then
			Ra = 688
			g(_b, Ea)
			X, ma, Va, ka = "scriptSettings", va.Config, up[3].value, {}
		elseif Ra >= 321 and Ra <= 323 then
			ma(P, ka)
			P, ka = {}, sa.value.Brightness
			P.Brightness = ka
			ka = sa.value.ClockTime
			P.ClockTime = ka
			ka = sa.value.ColorShift_Bottom
			P.ColorShift_Bottom = ka
			ka = sa.value.ColorShift_Top
			P.ColorShift_Top = ka
			ka = sa.value.OutdoorAmbient
			P.OutdoorAmbient = ka
			ka = sa.value.GeographicLatitude
			Ra, P.GeographicLatitude = (Ra + 165), ka
			ma = P
			ma = {value = ma}
			ka = {}
			P = ka
			P = {value = P}
			ka = false
			ka = {value = ka}
			Va = {value = Va}
			ca, Ba, X, Va.value = {}, "EnableLightingToggle", va.Visuals, fn_Rd({ka, sa, ma, P})
			ca.Flag = Ba
			hb, Ba = "enableLighting", up[3].value
		elseif Ra == 324 then
			b = b(Ga)
			ya.Desc = b
			Ra, ya.Values = 373, Sa
			b = Sa[1]
			ya.Value = b
			b = "xlarge"
			ya.Size = b
			b = fn_ra({wa, x})
			ya.Callback = b
			_a, s = s, s.Dropdown
		elseif Ra == 326 then
			Ra, ua = 800, ua(ca)
			ca = q.value.DisplayName
			X = (ua .. ca)
			Va.Title = X
			X = fn_I()
			Va.Callback = X
			P, ka = P.Button, P
		elseif Ra == 327 then
			ma(P, ka)
			Va, Ra, ka, ma = "UIToggleKeybind", 493, {}, va.Config
			ka.Flag = Va
			X, Va = "toggleUIKeyTitle", up[3].value
		elseif Ra >= 328 and Ra <= 332 then
			aa = aa(v, c)
			w.value.BombTimerValueSlider = aa
			c, fb, Ra, aa = {}, "AutoGrabBombToggle", (Ra + 382), va.ProXFeatures
			c.Flag = fb
			fb, Ya = up[3].value, "autoGrabBomb"
		elseif Ra == 333 then
			ma(P, ka)
			ma = false
			ma = {value = ma}
			P = nil
			P = {value = P}
			ka = nil
			ka = {value = ka}
			Va = {value = Va}
			Va.value = fn_Oa({ka})
			X = {value = X}
			X.value = fn_Yb({ka})
			ua = {value = ua}
			ua.value = fn_ba({P, Va})
			ca = {value = ca}
			Ra, ca[2] = 900, ca
			ca.value = fn_s({P, X})
			Ba = {value = Ba}
			hb, Ba.value = q.value.CharacterAdded, fn_Pa({ma, ua, ca})
			hb, i, F = hb.Connect, hb, fn_Qa({Ba})
		elseif Ra == 334 then
			Ra, xa = (Ra + 108), xa(o)
			x.Title = xa
			o, xa = "flightDesc2", up[3].value
		elseif Ra == 335 then
			Ra = 239
			i(F)
		elseif Ra >= 336 and Ra <= 339 then
			Qa(ib, la)
			G, la, Qa = "PinAutoButtonToggle", {}, va.Movement
			Ra, la.Flag = 1003, G
			eb, G = "pinAutoButton", up[3].value
		elseif Ra == 340 then
			hb = hb(i, F)
			w.value.HeadlessToggle = hb
			hb = false
			hb = {value = hb}
			F = {}
			i = F
			i = {value = i}
			F = {value = F}
			F.value = fn_ja({i})
			B = {value = B}
			B.value = fn_Db({i})
			Ta = {value = Ta}
			Ra, Ta.value = 347, fn_Fa({i})
			ba = {value = ba}
			ba.value, qa = fn_qc({hb, F, Ta, B}), q.value.CharacterAdded
			x, qa, xa = qa, qa.Connect, fn_U({ba})
		elseif Ra >= 341 and Ra <= 347 then
			qa(x, xa)
			qa, xa, o = va.Other, {}, "KorbloxToggle"
			Ra, xa.Flag = 285, o
			o, Ca = up[3].value, "korblox"
		elseif Ra >= 348 and Ra <= 349 then
			Ra, gb = 528, gb(T)
			eb.Title = gb
			gb, T = up[3].value, "strafeDistanceDesc"
		elseif Ra == 350 then
			Va = Va(X, ua, ca)
			Ra, ka.Color = (609 - Ra), Va
			P, ma = ma, ma.Paragraph
		elseif Ra >= 351 and Ra <= 356 then
			b = b(Ga)
			Ra, ya.Color = (Ra + 372), b
			_a, s = s, s.Paragraph
		elseif Ra >= 357 and Ra <= 360 then
			Ra, qa = (Ra + 445), qa(x, xa)
			w.value.KorbloxToggle = qa
			qa = va.Other
			x, qa = qa, qa.Divider
		elseif Ra >= 361 and Ra <= 362 then
			Ra = 295
			Qa(ib, la)
			G, la, Qa = "AutoFollowToggle", {}, va.Movement
			la.Flag = G
			G, eb = up[3].value, "autoFollow"
		elseif Ra >= 363 and Ra <= 365 then
			Ra, b = 996, b(Ga)
			ya.Title = b
			b, Ga = up[3].value, "enableDanceButtonDesc"
		elseif Ra == 366 then
			y = y(O)
			a.Desc = y
			y = false
			Ra, a.Value = 615, y
			y = "xlarge"
			a.Size = y
			y = fn_Bd({wa, W, w, ua, cb[2], bb, cb[3], o, La})
			a.Callback = y
			Y, h = Y.Toggle, Y
		elseif Ra >= 367 and Ra <= 368 then
			Ra, la = 149, la(G)
			ib.Desc = la
			G, la = c.value, tostring
		elseif Ra == 369 then
			Ra, D = (Ra + 142), D(aa)
			oa.Title = D
			D, aa = tostring, m.value.gJump
		elseif Ra >= 370 and Ra <= 371 then
			Ra, gb = (Ra + 549), gb(T)
			eb.Desc = gb
			gb, T = tostring, ca.value
		elseif Ra >= 372 and Ra <= 373 then
			s = s(_a, ya)
			w.value.SelectDanceDropdown = s
			s, ya, b = va.Other, {}, ""
			Ra, ya.Title = (1391 - Ra), b
			s, _a = s.Divider, s
		elseif Ra == 374 then
			gb = gb(T)
			eb.Value = gb
			gb = "xlarge"
			eb.Size = gb
			gb = fn_oa({ua, cb[2], cb[3]})
			eb.Callback = gb
			la, Ra, G = la.Input, 428, la
		elseif Ra >= 375 and Ra <= 378 then
			K = K(ga)
			O.Desc = K
			K = false
			O.Value = K
			Ra, K = (Ra + 617), "xlarge"
			O.Size = K
			K = fn_Od({ma, Ba})
			O.Callback = K
			y, a = a, a.Toggle
		elseif Ra >= 379 and Ra <= 380 then
			r(J)
			Ra = (((Oa >= fa) and (238)) or (143))
		elseif Ra >= 381 and Ra <= 382 then
			Ra, la = (894 - Ra), la(G, eb)
			w.value.StrafeSpeedInput = la
			gb, eb, la = "FollowDurationInput", {}, va.Movement
			eb.Flag = gb
			gb, T = up[3].value, "followDuration"
		elseif Ra >= 383 and Ra <= 384 then
			oa = oa(D)
			ga.Desc = oa
			oa = "navigation"
			ga.Image = oa
			oa = 28
			ga.ImageSize = oa
			oa = "White"
			Ra, ga.Color = (Ra + 488), oa
			K, O = O, O.Paragraph
		elseif Ra == 385 then
			Ra, Va = (1318 - Ra), Va(X)
			ka.Title = Va
			X, Va = "toggleUIDesc", up[3].value
		elseif Ra >= 386 and Ra <= 389 then
			hb = hb(i)
			Ba.Title = hb
			Ra, i, hb = (375774 / Ra), "recordingModeDesc", up[3].value
		elseif Ra >= 390 and Ra <= 391 then
			ua = ua(ca)
			X.Title = ua
			Ra, ua = (552 - Ra), "power"
			X.Icon = ua
			ua = "xlarge"
			X.Size = ua
			ua = fn_S({ea, cb[1], cb[3], cb[2]})
			X.Callback = ua
			ka, Va = ka.Button, ka
		elseif Ra == 392 then
			c(fb, Ya)
			Ra = (((N > n) and (110)) or (Ra + (-226)))
		elseif Ra >= 393 and Ra <= 395 then
			G = G(eb)
			la.Title = G
			G = "refresh-cw"
			la.Icon = G
			Ra, G = 339, "xlarge"
			la.Size = G
			G = fn_Gb({Sa, Ca})
			la.Callback = G
			Qa, ib = Qa.Button, Qa
		elseif Ra == 396 then
			Ra = 660
			Qa(ib, la)
			Qa, la, G, eb = va.Movement, {}, up[3].value, "autoFollowSettings"
		elseif Ra == 397 then
			ba = ba(qa, x)
			w.value.EnableFlightToggle = ba
			x, xa, ba = {}, "FlightSpeedInput", va.Movement
			x.Flag = xa
			Ra, xa, o = (104014 / Ra), up[3].value, "flightSpeed"
		elseif Ra == 398 then
			Ca = Ca(m, wa)
			w.value.AutoReadyToggle = Ca
			Sa, wa, Ca = "", {}, va.Teleport
			Ra, wa.Title = (231238 / Ra), Sa
			Ca, m = Ca.Divider, Ca
		elseif Ra == 399 then
			ua = ua(ca)
			Ba, F = q.value.AccountAge, _G
			F, i = "Arabic", F.SelectedLanguage
			hb = (i == F)
			Ra = ((hb and (121)) or (171))
		elseif Ra >= 400 and Ra <= 402 then
			K = K(ga, oa)
			w.value.InvisibleModeToggle = K
			K, D, oa = va.Movement, "", {}
			Ra, oa.Title = 685, D
			ga, K = K, K.Divider
		elseif Ra >= 403 and Ra <= 404 then
			v = v(c)
			aa.Title = v
			Ra, v = 162, "send"
			aa.Icon = v
			v = "xlarge"
			aa.Size = v
			v = fn_Ld({O, K, cb[3], cb[2]})
			aa.Callback = v
			D, oa = oa, oa.Button
		elseif Ra == 405 then
			Ra, K = (Ra + (-27)), K(ga)
			O.Title = K
			ga, K = "disableAutoJoin", up[3].value
		elseif Ra == 406 then
			O = O(K)
			Ra, y.Title = (Ra + 104), O
			O, K = up[3].value, "randomSkinDesc"
		elseif Ra == 407 then
			aa = aa(v, c)
			w.value.BombTimerLimitToggle = aa
			c, fb, aa = {}, "BombTimerValueSlider", va.ProXFeatures
			c.Flag = fb
			fb, Ra, Ya = up[3].value, 417, "bombTimerValue"
		elseif Ra >= 408 and Ra <= 412 then
			s = s(_a)
			Ra, W.name = 730, s
			s = "182435998"
			W.id = s
			ya, _a, s, bb = "dance2", up[3].value, {}, W
		elseif Ra == 413 then
			gb = gb(T)
			Ra, eb.Desc = 434, gb
			T, gb = ka.value, tostring
		elseif Ra >= 414 and Ra <= 416 then
			ua = ua(ca)
			Ra, X.Title = 816, ua
			ca, ua = "updateLogRecentDesc", up[3].value
		elseif Ra == 417 then
			fb = fb(Ya)
			c.Title = fb
			fb, Ra, Ya = up[3].value, 271, "bombTimerValueDesc"
		elseif Ra >= 418 and Ra <= 420 then
			i(F, B)
			i = q.value.Character
			Ra = ((i and (544 - Ra)) or (657 - Ra))
		elseif Ra >= 421 and Ra <= 422 then
			g(_b, Ea)
			Ra, Ma, g, Pa, Ea = 699, up[3].value, va.ProXFeatures, "warningText", {}
		elseif Ra == 423 then
			ma = ma(P, ka)
			Ra, w.value.SelectThemeDropdown = 481, ma
			ma, ka, Va = va.Config, {}, ""
			ka.Title = Va
			ma, P = ma.Divider, ma
		elseif Ra == 424 then
			fb = fb(Ya)
			c.Desc = fb
			fb = false
			Ra, c.Value = 647, fb
			fb = "xlarge"
			c.Size = fb
			fb = fn_F({bb, s, W, cb[2]})
			c.Callback = fb
			v, aa = aa, aa.Toggle
		elseif Ra == 425 then
			y = y(O)
			a.Title = y
			O, Ra, y = "changeSkinDesc", (116025 / Ra), up[3].value
		elseif Ra >= 426 and Ra <= 427 then
			gb = gb(T)
			Ra, eb.Desc = 458, gb
			T, gb = X.value, tostring
		elseif Ra == 428 then
			la = la(G, eb)
			w.value.RotationSpeedInput = la
			gb, eb, la = "AdhesionForceInput", {}, va.Movement
			Ra, eb.Flag = (270068 / Ra), gb
			gb, T = up[3].value, "adhesionForce"
		elseif Ra == 429 then
			v = v(c, fb)
			w.value.AntiFireToggle = v
			v = false
			v = {value = v}
			c = 75
			c = {value = c}
			fb = nil
			Ra, fb = (201201 / Ra), {value = fb}
			Ya = nil
			Ya = {value = Ya}
			r = nil
			r = {value = r}
			J = {value = J}
			J.value = fn__b({v, q, r, c, Ya})
			za = {value = za}
			za.value = fn_za({fb, q, J, Ya, r})
			jb = {value = jb}
			jb.value, ib, M = fn_Da({fb, Ya, r}), fn_Qd({J}), Na.value.InputBegan
			Qa, M = M, M.Connect
		elseif Ra == 430 then
			Va = Va(X, ua)
			Va = {value = Va}
			X, hb, Ra, ca, i = va.Info, up[3].value, 888, {}, "fps"
		elseif Ra >= 431 and Ra <= 433 then
			aa = aa(v, c)
			w.value.AutoPassBombToggle = aa
			aa, c, fb = va.ProXFeatures, {}, "BombTimerLimitToggle"
			Ra, c.Flag = (1283 - Ra), fb
			fb, Ya = up[3].value, "bombTimerLimit"
		elseif Ra >= 434 and Ra <= 437 then
			gb = gb(T)
			eb.Value = gb
			Ra, gb = (165788 / Ra), "xlarge"
			eb.Size = gb
			gb = fn_Ec({ka, cb[2], cb[3]})
			eb.Callback = gb
			G, la = la, la.Input
		elseif Ra == 438 then
			Ra = 703
			ma(P, ka)
			ma, Va, X, ka = va.Config, up[3].value, "configManagerTitle", {}
		elseif Ra == 439 then
			i(F)
			Ra = (((N >= n) and (68)) or (Ra + (-200)))
		elseif Ra == 440 then
			Ra = 624
			ma(P, ka)
			ma, ka, Va, X = va.Config, {}, up[3].value, "toggleUIButton"
		elseif Ra == 441 then
			ba = ba(qa, x)
			w.value.FlightSpeedInput = ba
			Ra, x, xa, o, ba = (420273 / Ra), {}, up[3].value, "stopFlight", va.Movement
		elseif Ra == 442 then
			xa = xa(o)
			x.Desc = xa
			xa = false
			Ra, x.Value = (Ra + (-45)), xa
			xa = "xlarge"
			x.Size = xa
			xa = fn_Ta({Ta, i})
			x.Callback = xa
			qa, ba = ba, ba.Toggle
		elseif Ra >= 443 and Ra <= 445 then
			X = X(ua, ca)
			X = {value = X}
			Ra, X[2] = 277, X
			F, ua, i, Ba = "ping", va.Info, up[3].value, {}
		elseif Ra >= 446 and Ra <= 448 then
			K = K(ga, oa)
			w.value.TpOnCloseToggle = K
			K, oa, D = va.Movement, {}, "HideRealBodyToggle"
			oa.Flag = D
			aa, Ra, D = "hideRealBody", (Ra + (-297)), up[3].value
		elseif Ra >= 449 and Ra <= 450 then
			D = D(aa)
			oa.Title = D
			D = m.value.flyA
			oa.Value = D
			Ra, D = 719, "xlarge"
			oa.Size = D
			D = fn_Nd({m})
			oa.Callback = D
			ga, K = K, K.Toggle
		elseif Ra == 451 then
			ga(oa, D)
			ga = {value = ga}
			ga.value = fn_jd({qa, q})
			oa = {value = oa}
			oa.value = fn_la({E})
			D = {value = D}
			D.value = fn_R({b, oa, _a, ya})
			aa = {value = aa}
			aa.value = fn_eb({q})
			v = {value = v}
			v.value = fn_jb({O, q, h})
			c = {value = c}
			c.value = fn_hc({Ba, v, B, l, Va, ga, F, hb, x, i})
			fb = {value = fb}
			fb.value = fn_Aa({F, B, x, i})
			r, Ya = q.value.Character, fn_Ra({c, fb})
			Ra = ((r and (181)) or (238))
		elseif Ra >= 452 and Ra <= 454 then
			b = b(Ga)
			Ra, ya.name = (1441 - Ra), b
			b = "128777973"
			ya.id = b
			_a, Fa, Ga, b = ya, "point", up[3].value, {}
		elseif Ra == 455 then
			Va = Va(X)
			Ra, ka.IconColor = 714, Va
			ma, P = ma.Tab, ma
		elseif Ra >= 456 and Ra <= 457 then
			D = D(aa)
			oa.Title = D
			Ra, D = 448, m.value.tpOnClose
			oa.Value = D
			D = "xlarge"
			oa.Size = D
			D = fn_u({m})
			oa.Callback = D
			K, ga = K.Toggle, K
		elseif Ra == 458 then
			Ra, gb = 540, gb(T)
			eb.Value = gb
			gb = "xlarge"
			eb.Size = gb
			gb = fn_Ya({X, cb[2], cb[3]})
			eb.Callback = gb
			G, la = la, la.Input
		elseif Ra == 459 then
			B = B(Ta)
			F.Title = B
			Ra, Ta, B = (346545 / Ra), "headlessDesc", up[3].value
		elseif Ra >= 460 and Ra <= 461 then
			Qa = Qa(ib, la)
			w.value.AutoHoldDistanceInput = Qa
			G, la, Qa = "", {}, va.Movement
			la.Title = G
			Ra, Qa, ib = (182556 / Ra), Qa.Divider, Qa
		elseif Ra >= 462 and Ra <= 465 then
			Ra = (137640 / Ra)
			ca(Ba, hb)
			i, F, hb, ca = up[3].value, "findServer", {}, va.Info
		elseif Ra >= 466 and Ra <= 469 then
			Ra = 727
			M(Qa, ib)
			ib, M, la = {}, va.ProXFeatures, "PowerJumpToggle"
			ib.Flag = la
			la, G = up[3].value, "powerJump"
		elseif Ra == 470 then
			ua = ua(ca)
			ca = q.value.UserId
			X = (ua .. ca)
			Va.Title = X
			Ra, X = 983, fn_Qc()
			Va.Callback = X
			P, ka = P.Button, P
		elseif Ra == 474 then
			Ra, Sa = 905, Sa(bb)
			wa.Title = Sa
			Sa, bb = up[3].value, "autoReadyDesc"
		elseif Ra >= 475 and Ra <= 476 then
			J(za, jb)
			jb = workspace
			Ra, za = 774, jb.Arenas
			J, jb = za.ChildRemoved, r.value
			J, za = J.Connect, J
		elseif Ra >= 477 and Ra <= 481 then
			ma(P, ka)
			Va, ka, X, Ra, ma = up[3].value, {}, "toggleUITitle", 385, va.Config
		elseif Ra == 482 then
			Va = Va(X)
			ka.Desc = Va
			Va = "K"
			ka.Value = Va
			Va = "xlarge"
			ka.Size = Va
			Ra, Va = 287, fn_Q({ea, cb[2], cb[3]})
			ka.Callback = Va
			P, ma = ma, ma.Keybind
		elseif Ra >= 483 and Ra <= 485 then
			Y(h, a)
			Y = {value = Y}
			h, Ra, y, Y.value, O, K = va.Other, 406, {}, fn_E(), up[3].value, "randomSkin"
		elseif Ra >= 486 and Ra <= 487 then
			Ra, Ba = 889, Ba(hb)
			ca.Title = Ba
			hb, Ba = "lightingDesc", up[3].value
		elseif Ra == 488 then
			gb = gb(T)
			Ra, eb.Desc = 678, gb
			gb, T = tostring, P.value
		elseif Ra == 489 then
			m = m(wa, Sa)
			w.value.WallHopToggle = m
			Sa, m, bb = {}, va.Movement, ""
			Sa.Title = bb
			wa, Ra, m = m, 280, m.Divider
		elseif Ra >= 490 and Ra <= 492 then
			ka(Va, X)
			ka, ca, Ra, X, ua = va.Config, "updateLogCore", 951, {}, up[3].value
		elseif Ra == 493 then
			Va = Va(X)
			Ra, ka.Title = (975 - Ra), Va
			X, Va = "toggleUIKeyDesc", up[3].value
		elseif Ra >= 494 and Ra <= 497 then
			i(F)
			Ra = ((ma.value and (3)) or (239))
		elseif Ra >= 498 and Ra <= 499 then
			Ra, O = 599, O(K)
			y.Title = O
			O, K = up[3].value, "streakModeDesc"
		elseif Ra == 500 then
			Ra, D = (423500 / Ra), D(aa, v, c)
			oa.Color = D
			K, ga = K.Paragraph, K
		elseif Ra == 501 then
			Ra, O = 627, O(K, ga)
			w.value.SelectArenaDropdown = O
			O, oa, ga = va.Teleport, "ShowArenaToggle", {}
			ga.Flag = oa
			D, oa = "showArena", up[3].value
		elseif Ra == 502 then
			Ra = 99
			ja(Ua, ia)
		elseif Ra == 503 then
			v = v(c)
			aa.Title = v
			v = "map-pin"
			aa.Icon = v
			v = "xlarge"
			aa.Size = v
			v = fn_dd({q, O, cb[3], cb[2]})
			Ra, aa.Callback = 931, v
			oa, D = oa.Button, oa
		elseif Ra >= 504 and Ra <= 505 then
			M = M(Qa, ib)
			w.value.PowerJumpToggle = M
			M, la, ib = va.ProXFeatures, "PowerJumpForceInput", {}
			ib.Flag = la
			G, Ra, la = "powerJumpForce", (451975 / Ra), up[3].value
		elseif Ra >= 506 and Ra <= 507 then
			Ra, Qa = (98865 / Ra), Qa(ib, la)
			w.value.PinAutoButtonToggle = Qa
			G, la, Qa = "AutoHoldToggle", {}, va.Movement
			la.Flag = G
			eb, G = "autoHold", up[3].value
		elseif Ra == 508 then
			Qa = Qa(ib, la)
			w.value.AutoHoldToggle = Qa
			la, Qa, G = {}, va.Movement, ""
			la.Title = G
			Qa, Ra, ib = Qa.Divider, 575, Qa
		elseif Ra == 509 then
			Sa = Sa(bb, W, s, _a)
			Sa = {value = Sa}
			bb = false
			bb = {value = bb}
			s = {}
			W = s
			W = {value = W}
			Ra, W[2] = (1299 - Ra), W
			s = 0
			s = {value = s}
			b, Ga = {}, 2
			b.AgentRadius = Ga
			Ga = true
			b.AgentCanJump = Ga
			Ga = 5
			b.AgentHeight = Ga
			ya, _a = I, I.CreatePath
		elseif Ra == 510 then
			O = O(K)
			Ra, y.Desc = (Ra + 57), O
			O = "shuffle"
			y.Icon = O
			O = "xlarge"
			y.Size = O
			O = fn_Hc({Y, La, cb[2], cb[3]})
			y.Callback = O
			h, a = h.Button, h
		elseif Ra == 511 then
			D = D(aa)
			oa.Value = D
			D = "xlarge"
			oa.Size = D
			D = fn_Vb({m})
			oa.Callback = D
			Ra, K, ga = 864, K.Input, K
		elseif Ra == 512 then
			Ra, gb = 764, gb(T)
			eb.Title = gb
			gb, T = up[3].value, "followDurationDesc"
		elseif Ra >= 513 and Ra <= 514 then
			Ra, ua = 582, ua(ca)
			X.Color = ua
			Va, ka = ka, ka.Paragraph
		elseif Ra == 515 then
			G = G(eb)
			la.Value = G
			G = "xlarge"
			la.Size = G
			G = fn_pc({V, cb[2], cb[3]})
			la.Callback = G
			ib, Ra, Qa = Qa, (976 - Ra), Qa.Input
		elseif Ra == 516 then
			Ra = (Ra + 419)
			ca(Ba, hb)
			ca, F, i, hb = va.Info, "rejoin", up[3].value, {}
		elseif Ra == 517 then
			i = i(F, B)
			w.value.SpeedTypeDropdown = i
			Ra, i, Ta, B = (512864 / Ra), va.Movement, "SpeedLevelInput", {}
			B.Flag = Ta
			ba, Ta = "speedLevel", up[3].value
		elseif Ra == 518 then
			Ra, y = (1095 - Ra), y(O)
			a.Title = y
			O, y = "skinChangerNameDesc", up[3].value
		elseif Ra >= 519 and Ra <= 520 then
			Ra, y = 984, y(O, K)
			w.value.JoinMethodDropdown = y
			K, y, ga = {}, va.Teleport, "TargetPlayerDropdown"
			K.Flag = ga
			ga, oa = up[3].value, "targetPlayer"
		elseif Ra >= 521 and Ra <= 523 then
			G = G(eb)
			la.Title = G
			G = ""
			la.Desc = G
			G = "timer"
			Ra, la.Image = (394918 / Ra), G
			G = 24
			la.ImageSize = G
			eb = Color3
			gb, T, eb, G = 180, 80, 255, eb.fromRGB
		elseif Ra == 524 then
			G = G(eb)
			la.Desc = G
			G = false
			la.Value = G
			G = "xlarge"
			Ra, la.Size = (1032 - Ra), G
			G = fn_ic({Ga, cb[2], cb[3]})
			la.Callback = G
			ib, Qa = Qa, Qa.Toggle
		elseif Ra >= 525 and Ra <= 527 then
			Ba = Ba(hb, i)
			Ra, w.value.AntiLagToggle = (419475 / Ra), Ba
			Va, ka, ma, X = up[3].value, {}, va.Other, "otherScripts"
		elseif Ra == 528 then
			gb = gb(T)
			eb.Desc = gb
			Ra, gb, T = 618, tostring, ma.value
		elseif Ra == 529 then
			ua = ua(ca)
			X.Title = ua
			ua = "refresh-cw"
			X.Icon = ua
			ua = "xlarge"
			X.Size = ua
			Ra, ua = (717 - Ra), fn_Yc({cb[2], cb[3], cb[1], ea})
			X.Callback = ua
			ka, Va = ka.Button, ka
		elseif Ra >= 530 and Ra <= 534 then
			Ta = Ta(ba)
			B.Desc = Ta
			Ra, ba, Ta = (346032 / Ra), ka.value, tostring
		elseif Ra >= 535 and Ra <= 538 then
			ka(Va, X)
			X, ka, Ra, ca, ua = {}, va.Config, 1016, "mainFeaturesList", up[3].value
		elseif Ra >= 539 and Ra <= 540 then
			la = la(G, eb)
			w.value.MinDistanceInput = la
			la, eb, Ra, gb = va.Movement, {}, 591, "RotationSpeedInput"
			eb.Flag = gb
			gb, T = up[3].value, "rotationSpeed"
		elseif Ra == 541 then
			D = D(aa)
			oa.Value = D
			Ra, D = (496638 / Ra), "xlarge"
			oa.Size = D
			D = fn_yd({m})
			oa.Callback = D
			ga, K = K, K.Input
		elseif Ra >= 542 and Ra <= 543 then
			Ra = 348
			la(G, eb)
			eb, la, gb = {}, va.Movement, "StrafeDistanceInput"
			eb.Flag = gb
			T, gb = "strafeDistance", up[3].value
		elseif Ra == 544 then
			fb = fb(Ya)
			c.Title = fb
			Ra, fb, Ya = 227, up[3].value, "autoPassBombDesc"
		elseif Ra >= 545 and Ra <= 547 then
			Ya = Ya(r)
			Ra, fb.Title = 810, Ya
			Ya, r = up[3].value, "bombEvasionDesc"
		elseif Ra == 551 then
			Ra, ma = 680, ma(P, ka)
			w.ProXFeatures = ma
			ma, ka, Va, X = Da.Settings, {}, up[3].value, "config"
		elseif Ra == 552 then
			Ra, Va = 604, Va(X)
			ka.IconColor = Va
			ma, P = ma.Tab, ma
		elseif Ra == 553 then
			D = D(aa)
			Ra, oa.Title = (Ra + 324), D
			aa, D = "invisibleModeDesc", up[3].value
		elseif Ra >= 554 and Ra <= 556 then
			h = h(a, y)
			w.value.StreakModeDropdown = h
			h = {value = h}
			a, h.value = fn_V({q}), fn_ab({_a})
			a, findTargetPlayer = fn_od({q}), a
			a, isInGame = fn_ya({Va, ya, P, q, h, _a}), a
			a, findPlayerInArenas = fn_ea({ya, P, b}), a
			a, findBestSlot = fn_Eb({Ba, F, q, ma, x, ka, _a, xa, Xa, Ga}), a
			startAutoJoinLoop, K, O, a = a, "AutoJoinToggle", {}, va.Teleport
			Ra, O.Flag = 405, K
			K, ga = up[3].value, "enableAutoJoin"
		elseif Ra >= 557 and Ra <= 566 then
			x = x(xa)
			qa.Desc = x
			x = false
			qa.Value = x
			x = "xlarge"
			qa.Size = x
			x = fn_pb({ma, P})
			qa.Callback = x
			Ra, Ta, ba = 704, Ta.Toggle, Ta
		elseif Ra >= 567 and Ra <= 570 then
			Ra = 664
			h(a, y)
			X, ka, ma, Va = "proxFeatures", {}, va.ProXFeatures, up[3].value
		elseif Ra == 571 then
			oa = oa(D)
			ga.Title = oa
			ga.Values = y.value
			oa = y.value[1]
			ga.Value = oa
			oa = "xlarge"
			ga.Size = oa
			Ra, oa = (286071 / Ra), fn_gb({Va, Ta, B, y})
			ga.Callback = oa
			O, K = O.Dropdown, O
		elseif Ra == 572 then
			Ra = 132
			ka(Va)
		elseif Ra == 573 then
			gb = gb(T, f, ra)
			eb.Color = gb
			G, Ra, la = la, (Ra + 164), la.Paragraph
		elseif Ra >= 574 and Ra <= 575 then
			Qa(ib, la)
			Ra, eb, G, la, Qa = (1096 - Ra), "autoHoldSettings", up[3].value, {}, va.Movement
		elseif Ra >= 576 and Ra <= 577 then
			y = y(O)
			a.Desc = y
			y = ""
			a.Value = y
			y = "xlarge"
			a.Size = y
			y = fn_vc({_a})
			Ra, a.Callback = 134, y
			h, Y = Y, Y.Input
		elseif Ra >= 578 and Ra <= 581 then
			Ca(m, wa)
			Ra, Ca = (178948 / Ra), false
			Ca = {value = Ca}
			m = nil
			m = {value = m}
			W, wa, bb = "AntiAfkToggle", va.Teleport, {}
			bb.Flag = W
			W, s = up[3].value, "antiAfkEnabled"
		elseif Ra == 582 then
			Ra = (Ra + (-166))
			ka(Va, X)
			X, ka, ua, ca = {}, va.Config, up[3].value, "updateLogRecent"
		elseif Ra >= 583 and Ra <= 586 then
			Ra, Ma = (Ra + 158), Ma(Pa)
			Ea.Desc = Ma
			Ma = 1
			Ea.Step = Ma
			Pa, ja = {}, 0
			Pa.Min = ja
			ja = 10
			Pa.Max = ja
			ja = 0
			Pa.Default = ja
			Ma = Pa
			Ea.Value = Ma
			Ma = "xlarge"
			Ea.Size = Ma
			Ma = fn_bc({gb, G, E, M, q, eb, na})
			Ea.Callback = Ma
			_b, g = g, g.Slider
		elseif Ra >= 587 and Ra <= 588 then
			Ra = 252
			Y(h, a)
			O, Y, a, y = "resetSkin", va.Other, {}, up[3].value
		elseif Ra >= 589 and Ra <= 590 then
			Ya = Ya(r)
			fb.Desc = Ya
			Ya = false
			fb.Value = Ya
			Ya = "xlarge"
			fb.Size = Ya
			Ya = fn_kb({Ba, D, K, cb[2]})
			fb.Callback = Ya
			v, Ra, c = v.Toggle, 429, v
		elseif Ra >= 591 and Ra <= 594 then
			gb = gb(T)
			eb.Title = gb
			Ra, T, gb = 908, "rotationSpeedDesc", up[3].value
		elseif Ra == 595 then
			ua = ua(ca)
			Ra, X.Title = (2823 - Ra), ua
			ua, ca = up[3].value, "updateLogExtraDesc"
		elseif Ra >= 596 and Ra <= 599 then
			O = O(K)
			y.Desc = O
			y.Values = Y
			O = Y[1]
			y.Value = O
			O = "xlarge"
			y.Size = O
			O = fn__d({Sa})
			Ra, y.Callback = (333044 / Ra), O
			h, a = h.Dropdown, h
		elseif Ra >= 600 and Ra <= 601 then
			Ra = 362
			Qa(ib, la)
			Qa, la = E.value.PlayerRemoving, fn_Kc({F, ya})
			Qa, ib = Qa.Connect, Qa
		elseif Ra == 602 then
			ca = ca()
			Ra = (((Oa < fa) and (Ra + (-348))) or (39130 / Ra))
		elseif Ra == 604 then
			ma = ma(P, ka)
			w.Config = ma
			ka, Va, Ra, ma, X = {}, up[3].value, 251, Da.Settings, "developer"
		elseif Ra == 607 then
			ca = ca(Ba)
			hb, Ra, Ba = "Kills", (392122 / Ra), ma.value
		elseif Ra >= 608 and Ra <= 612 then
			gb = gb(T)
			eb.Title = gb
			gb = "shuffle"
			eb.Icon = gb
			gb = "xlarge"
			eb.Size = gb
			gb = fn_Kd({ib})
			Ra, eb.Callback = (1154 - Ra), gb
			la, G = la.Button, la
		elseif Ra == 613 then
			Ra = (144668 / Ra)
			hb(i, F)
			X, Va, ma, ka = "autoJoin", up[3].value, va.Teleport, {}
		elseif Ra >= 614 and Ra <= 615 then
			Y = Y(h, a)
			Ra, w.value.AutoStreakToggle = 498, Y
			y, a, h = "4v4", "3v3", {}
			h[1], h[2] = a, y
			Y, h, O, y = h, va.Teleport, "StreakModeDropdown", {}
			y.Flag = O
			K, O = "streakMode", up[3].value
		elseif Ra >= 616 and Ra <= 618 then
			gb = gb(T)
			eb.Value = gb
			gb = "xlarge"
			eb.Size = gb
			gb = fn_qd({ma, cb[2], cb[3]})
			eb.Callback = gb
			G, Ra, la = la, 667, la.Input
		elseif Ra >= 619 and Ra <= 620 then
			Va = Va(X, ua, ca)
			ka.Color = Va
			Ra, ma, P = 1015, ma.Paragraph, ma
		elseif Ra == 621 then
			gb = gb(T)
			Ra, eb.Title = (265167 / Ra), gb
			gb, T = up[3].value, "minDistanceDesc"
		elseif Ra >= 622 and Ra <= 624 then
			Ra, Va = 327, Va(X)
			ka.Title = Va
			Va = "eye"
			ka.Icon = Va
			Va = "xlarge"
			ka.Size = Va
			Va = fn_Ma({ea})
			ka.Callback = Va
			P, ma = ma, ma.Button
		elseif Ra == 625 then
			Ra, Va = 619, Va(X)
			ka.Desc = Va
			Va = "users"
			ka.Image = Va
			Va = 28
			ka.ImageSize = Va
			X = Color3
			X, ua, Va, ca = 0, 200, X.fromRGB, 255
		elseif Ra == 626 then
			ba(qa, x)
			ba = false
			ba = {value = ba}
			Ra, ba[2] = 684, ba
			qa = nil
			qa = {value = qa}
			Ca, x, o = "DoubleJumpToggle", va.Movement, {}
			o.Flag = Ca
			Ca, m = up[3].value, "doubleJump"
		elseif Ra == 627 then
			oa = oa(D)
			Ra, ga.Title = (823 - Ra), oa
			D, oa = "showArenaDesc", up[3].value
		elseif Ra >= 628 and Ra <= 629 then
			oa = oa(D)
			ga.Title = oa
			Ra, oa, D = (1013 - Ra), up[3].value, "teleportDesc"
		elseif Ra >= 630 and Ra <= 632 then
			gb = gb(T)
			eb.Title = gb
			Ra, T, gb = (234101 / Ra), "adhesionForceDesc", up[3].value
		elseif Ra == 633 then
			Ra, bb = 807, bb(W, s, _a)
			Sa.Color = bb
			wa, m = m, m.Paragraph
		elseif Ra >= 634 and Ra <= 636 then
			x = x(xa, o)
			w.value.DoubleJumpToggle = x
			x = false
			x = {value = x}
			xa = nil
			xa = {value = xa}
			o = {value = o}
			o.value = fn_Sc()
			Ca = {value = Ca}
			Ca.value, Sa, m, bb = fn_gc({xa, Na, o, x, q}), {}, va.Movement, "WallHopToggle"
			Ra, Sa.Flag = 289, bb
			bb, W = up[3].value, "wallHop"
		elseif Ra == 637 then
			W = W(s)
			bb.Desc = W
			W = false
			bb.Value = W
			W = "xlarge"
			Ra, bb.Size = (639548 / Ra), W
			W = fn_Ka({Ca, m, q})
			bb.Callback = W
			wa, Sa = wa.Toggle, wa
		elseif Ra >= 638 and Ra <= 644 then
			Ta = Ta(ba)
			B.Value = Ta
			Ta = "xlarge"
			Ra, B.Size = 517, Ta
			Ta = fn_ld({P, ma, hb})
			B.Callback = Ta
			F, i = i, i.Dropdown
		elseif Ra >= 645 and Ra <= 646 then
			Ba = Ba(hb)
			ua = (ca .. Ba)
			X.Title = ua
			ua = fn_zc()
			Ra, X.Callback = 809, ua
			Va, ka = ka, ka.Button
		elseif Ra == 647 then
			aa = aa(v, c)
			w.value.AutoGrabBombToggle = aa
			aa = "Player Evasion"
			aa = {value = aa}
			Ra, aa[2] = (Ra + 19), aa
			fb, Ya, v = {}, "EvasionMethodDropdown", va.ProXFeatures
			fb.Flag = Ya
			Ya, r = up[3].value, "evasionMethod"
		elseif Ra >= 648 and Ra <= 651 then
			Ta = Ta(ba)
			B.Value = Ta
			Ta = "xlarge"
			Ra, B.Size = 907, Ta
			Ta = fn_M({ka})
			B.Callback = Ta
			i, F = i.Input, i
		elseif Ra == 652 then
			Ra = 470
			P(ka, Va)
			ca, Va, ua, P = "yourId", {}, up[3].value, va.Info
		elseif Ra == 653 then
			la = la(G)
			ib.Desc = la
			la = false
			ib.Value = la
			la = "xlarge"
			ib.Size = la
			la = fn_ib({v, za, jb, cb[2]})
			Ra, ib.Callback = (1158 - Ra), la
			Qa, M = M, M.Toggle
		elseif Ra == 654 then
			Ra, X = 1002, X(ua, ca)
			w.value.EnableLightingToggle = X
			X = false
			X = {value = X}
			ca = {}
			ua = ca
			ua = {value = ua}
			ca = {value = ca}
			ca.value, F, i, Ba = fn_sc({X, sa, ua}), "AntiLagToggle", {}, va.Visuals
			i.Flag = F
			F, B = up[3].value, "antiLag"
		elseif Ra >= 655 and Ra <= 659 then
			bb, W, s = bb(W)
			bb, W, s = iter(bb, W, s)
			_a, ya = bb(W, s)
			s = _a
			Ra = (((s == nil) and (244)) or (2636 / Ra))
		elseif Ra == 660 then
			G = G(eb)
			Ra, la.Title = (492360 / Ra), G
			G = ""
			la.Desc = G
			G = "settings"
			la.Image = G
			G = 24
			la.ImageSize = G
			eb = Color3
			eb, G, gb, T = 100, eb.fromRGB, 200, 255
		elseif Ra == 661 then
			b(Ga, Fa)
			Ra = (((pa < _) and (192)) or (Ra + (-646)))
		elseif Ra >= 662 and Ra <= 663 then
			gb = gb(T)
			Ra, eb.Title = (Ra + (-406)), gb
			gb, T = up[3].value, "notesDesc"
		elseif Ra == 664 then
			Va = Va(X)
			ka.Title = Va
			Va = ""
			ka.Desc = Va
			Va = "zap"
			Ra, ka.Image = 350, Va
			Va = 28
			ka.ImageSize = Va
			X = Color3
			Va, ca, X, ua = X.fromRGB, 0, 255, 165
		elseif Ra == 665 then
			G = G(eb)
			la.Value = G
			G = "xlarge"
			la.Size = G
			G = fn_pd({Fa, cb[2], cb[3]})
			la.Callback = G
			Ra, ib, Qa = 249, Qa, Qa.Input
		elseif Ra == 666 then
			Ya = Ya(r)
			fb.Title = Ya
			J, r, za = "Player Evasion", {}, "Go to Up + Spin"
			r[1], r[2] = J, za
			Ya = r
			fb.Values = Ya
			Ra, Ya = 787, J
			fb.Value = Ya
			Ya = "xlarge"
			fb.Size = Ya
			Ya = fn_Dd({aa, ca, a})
			fb.Callback = Ya
			c, v = v, v.Dropdown
		elseif Ra == 667 then
			Ra, la = (804 - Ra), la(G, eb)
			w.value.StrafeDistanceInput = la
			gb, la, eb = "StrafeAmplitudeInput", va.Movement, {}
			eb.Flag = gb
			T, gb = "strafeAmplitude", up[3].value
		elseif Ra == 668 then
			Ya = Ya(r)
			Ra, fb.Title = 590, Ya
			r, Ya = "antiFireDesc", up[3].value
		elseif Ra == 669 then
			eb = eb(gb, T, f)
			Ra, G.FakeRoot = (Ra + (-421)), eb
			gb = Vector3
			gb, eb = 2, gb.new
			T, f = gb, 1
		elseif Ra >= 670 and Ra <= 671 then
			D = D(aa)
			oa.Title = D
			D = m.value.shiftLockA
			oa.Value = D
			D = "xlarge"
			oa.Size = D
			Ra, D = (Ra + (-392)), fn_Cd({m})
			oa.Callback = D
			K, ga = K.Toggle, K
		elseif Ra == 672 then
			V = V(l)
			Fa.name = V
			V = "129423030"
			Fa.id = V
			Ga = Fa
			Sa[1], Sa[2], Sa[3], Sa[4], Sa[5], Sa[6], Sa[7] = bb, W, s, _a, ya, b, Ga
			wa = Sa
			Ra, wa = 659, {value = wa}
			bb = {}
			Sa, bb, W = bb, ipairs, wa.value
		elseif Ra >= 673 and Ra <= 679 then
			gb = gb(T)
			eb.Value = gb
			Ra, gb = 314, "xlarge"
			eb.Size = gb
			gb = fn_yb({P, cb[2], cb[3]})
			eb.Callback = gb
			la, G = la.Input, la
		elseif Ra == 680 then
			Va = Va(X)
			ka.Title = Va
			Va = "settings"
			Ra, ka.Icon = 552, Va
			X = Color3
			X, Va = "#5AFFB3", X.fromHex
		elseif Ra >= 681 and Ra <= 684 then
			Ra, Ca = 846, Ca(m)
			o.Title = Ca
			Ca, m = up[3].value, "doubleJumpDesc"
		elseif Ra == 685 then
			K(ga, oa)
			aa, Ra, D, oa, K = "invisibleSettings", (636365 / Ra), up[3].value, {}, va.Movement
		elseif Ra >= 686 and Ra <= 688 then
			Va = Va(X)
			Ra, ka.Title = (1463 - Ra), Va
			X, Va = "scriptDesc", up[3].value
		elseif Ra == 691 then
			ua = ua(ca)
			ca = q.value.Name
			X = (ua .. ca)
			Ra, Va.Title = 652, X
			X = fn_K()
			Va.Callback = X
			ka, P = P, P.Button
		elseif Ra >= 692 and Ra <= 694 then
			D = D(aa)
			oa.Title = D
			Ra, aa, D = 541, m.value.gSpeed, tostring
		elseif Ra >= 695 and Ra <= 697 then
			Ra = 902
			Ta(ba, qa)
			x, Ta, qa = "AutoBackshotToggle", va.Movement, {}
			qa.Flag = x
			xa, x = "autoBackshot", up[3].value
		elseif Ra == 698 then
			i(F, B)
			i = nil
			i = {value = i}
			F = 50
			F = {value = F}
			Ra, F[2] = 334, F
			B = false
			B = {value = B}
			Ta = {value = Ta}
			ba, Ta.value, xa, x = va.Movement, fn_Tb({i, B, F, Xa}), "EnableFlightToggle", {}
			x.Flag = xa
			o, xa = "enableFlight", up[3].value
		elseif Ra == 699 then
			Ma = Ma(Pa)
			Ra, Ea.Title = (Ra + 82), Ma
			Pa, Ma = "warningDesc", up[3].value
		elseif Ra >= 700 and Ra <= 703 then
			Va = Va(X)
			Ra, ka.Title = (Ra + (-415)), Va
			Va, X = up[3].value, "configManagerDesc"
		elseif Ra == 704 then
			Ta = Ta(ba, qa)
			Ra, w.value.AutoBackshotToggle = 844, Ta
			ma, X, ka, Va = va.Visuals, "visualSettings", {}, up[3].value
		elseif Ra == 705 then
			Ra = 715
			P(ka, Va)
			X, P, Va = "", va.Info, {}
			Va.Title = X
			P, ka = P.Divider, P
		elseif Ra == 706 then
			bb = bb(W)
			Sa.Desc = bb
			bb = "eye-off"
			Sa.Image = bb
			Ra, bb = 633, 28
			Sa.ImageSize = bb
			W = Color3
			bb, W, _a, s = W.fromRGB, 150, 200, 50
		elseif Ra >= 707 and Ra <= 713 then
			Ra, fb = 424, fb(Ya)
			c.Title = fb
			fb, Ya = up[3].value, "autoGrabBombDesc"
		elseif Ra == 714 then
			ma = ma(P, ka)
			w.Credits = ma
			ma, va = {}, w
			w = ma
			w = {value = w}
			ma = {value = ma}
			ca, P, Va, ua, Ra, ma.value = "yourName", va.Info, {}, up[3].value, 326, fn_Oc({q})
		elseif Ra == 715 then
			P(ka, Va)
			Va, ua, Ra, ca, P = {}, up[3].value, (566995 / Ra), "wins", va.Info
		elseif Ra >= 716 and Ra <= 719 then
			K = K(ga, oa)
			w.value.FlyInvisibleToggle = K
			Ra, D, K, oa = 671, "LockCameraToggle", va.Movement, {}
			oa.Flag = D
			aa, D = "lockCamera", up[3].value
		elseif Ra >= 720 and Ra <= 727 then
			la = la(G)
			ib.Title = la
			la, Ra, G = up[3].value, 653, "powerJumpDesc"
		elseif Ra == 728 then
			s(_a, ya)
			s = false
			s = {value = s}
			_a = ""
			_a = {value = _a}
			ya = q.value.Name
			ya = {value = ya}
			b = nil
			b = {value = b}
			Ga = {value = Ga}
			Ga.value = fn_mb({E})
			Fa = {value = Fa}
			Fa.value = fn_Ab()
			V = {value = V}
			V.value = fn_Lc()
			l = {value = l}
			Ra, l[2] = 733, l
			l.value = fn_Pc({V})
			u = {value = u}
			u.value = fn_Td()
			La = {value = La}
			Y, La.value = q.value.CharacterAdded, fn_Wc({s, l, q, cb[2], E, u, Fa, cb[3], Ga, b})
			Y, a, h = Y.Connect, fn_Hb({b, La}), Y
		elseif Ra >= 729 and Ra <= 732 then
			_a = _a(ya)
			s.name = _a
			_a = "182436842"
			s.id = _a
			_a, ya, b, Ra, W = {}, up[3].value, "dance3", 947, s
		elseif Ra == 733 then
			Ra = 518
			Y(h, a)
			a, Y, y = {}, va.Other, "SkinChangerNameInput"
			a.Flag = y
			y, O = up[3].value, "skinChangerNameInput"
		elseif Ra >= 734 and Ra <= 737 then
			la(G, eb)
			ka, Va, Ra, ma, X = {}, up[3].value, 817, va.Movement, "speedSettings"
		elseif Ra >= 738 and Ra <= 740 then
			ca = ca(Ba)
			X = (ua .. ca)
			Va.Title = X
			Ra, X = 753, fn_P()
			Va.Callback = X
			ka, P = P, P.Button
		elseif Ra >= 741 and Ra <= 742 then
			Qa(ib, la)
			Qa = nil
			Qa = {value = Qa}
			Ra, Qa[2] = (454104 / Ra), Qa
			ib = {value = ib}
			gb, ib.value, T, eb, la = up[3].value, fn_xd({Qa, w, Va, P, X, ca, ua, cb[3], ma, cb[2], ka}), "randomSettings", {}, va.Movement
		elseif Ra >= 743 and Ra <= 744 then
			g = g(_b, Ea)
			Ra, w.value.ReachLevelSlider = 421, g
			Ea, g, Ma = {}, va.ProXFeatures, ""
			Ea.Title = Ma
			_b, g = g, g.Divider
		elseif Ra >= 745 and Ra <= 752 then
			Ra, G = 742, G(eb, gb, T)
			la.Color = G
			Qa, ib = Qa.Paragraph, Qa
		elseif Ra == 753 then
			Ra, P = 607, P(ka, Va)
			P = {value = P}
			X, ka, ca, Ba = {}, va.Info, up[3].value, "kills"
		elseif Ra >= 754 and Ra <= 755 then
			B = B(Ta)
			F.Desc = B
			B = "user"
			Ra, F.Icon = (1095 - Ra), B
			B = false
			F.Value = B
			B = "xlarge"
			F.Size = B
			B = fn_Ic({ma, q, cb[2], ua, cb[3], ca})
			F.Callback = B
			hb, i = hb.Toggle, hb
		elseif Ra == 756 then
			Ra = (677376 / Ra)
			P(ka, Va)
			ca, ua, Va, P = "hack", up[3].value, {}, va.Info
		elseif Ra >= 757 and Ra <= 760 then
			Ra, G = 858, G(eb, gb, T)
			la.Color = G
			Qa, ib = Qa.Paragraph, Qa
		elseif Ra == 761 then
			Ra, K = 865, K(ga, oa)
			w.value.HideRealBodyToggle = K
			D, K, oa = "NoclipInvisibleToggle", va.Movement, {}
			oa.Flag = D
			aa, D = "noclipInvisible", up[3].value
		elseif Ra >= 762 and Ra <= 763 then
			ma, P = ma(P)
			ka = ma
			Ra = ((ka and (64008 / Ra)) or (946 - Ra))
		elseif Ra == 764 then
			gb = gb(T)
			Ra, eb.Desc = (Ra + (-624)), gb
			T, gb = Va.value, tostring
		elseif Ra >= 765 and Ra <= 774 then
			J(za, jb)
			Ra = (((Ha >= d) and (127)) or (971 - Ra))
		elseif Ra == 775 then
			Va = Va(X)
			ka.Desc = Va
			Ra, Va = 893, "settings"
			ka.Image = Va
			Va = 28
			ka.ImageSize = Va
			Va = "White"
			ka.Color = Va
			ma, P = ma.Paragraph, ma
		elseif Ra >= 776 and Ra <= 777 then
			eb = eb(gb, T, f)
			Ra, G["Left Arm"] = (Ra + (-472)), eb
			gb = Vector3
			gb, T, eb = 1, 2, gb.new
			f = gb
		elseif Ra >= 778 and Ra <= 779 then
			Ta = Ta(ba)
			B.Desc = Ta
			Ta = false
			B.Value = Ta
			Ta = "xlarge"
			B.Size = Ta
			Ta = fn_Ja({hb})
			B.Callback = Ta
			Ra, i, F = 948, i.Toggle, i
		elseif Ra >= 780 and Ra <= 784 then
			Ma = Ma(Pa)
			Ea.Desc = Ma
			Ma = "alert-triangle"
			Ea.Image = Ma
			Ma = 28
			Ra, Ea.ImageSize = (672441 / Ra), Ma
			Pa = Color3
			Ma, Pa = Pa.fromRGB, 100
			ja, Ua = Pa, 225
		elseif Ra == 785 then
			Ra, Ma = (Ra + (-199)), Ma(Pa)
			Ea.Title = Ma
			Pa, Ma = "reachLevelDesc", up[3].value
		elseif Ra >= 786 and Ra <= 787 then
			v = v(c, fb)
			Ra, w.value.EvasionMethodDropdown = 547, v
			Ya, fb, v = "BombEvasionToggle", {}, va.ProXFeatures
			fb.Flag = Ya
			Ya, r = up[3].value, "bombEvasion"
		elseif Ra == 788 then
			s = s(_a, ya)
			w.value.EnableDanceButtonToggle = s
			ya, b, s = {}, "SelectDanceDropdown", va.Other
			ya.Flag = b
			Ga, Ra, b = "selectDance", 217, up[3].value
		elseif Ra == 789 then
			Ra = 418
			ma(P, ka)
			ma = false
			ma = {value = ma}
			P = "Speed 1 (Velocity)"
			P = {value = P}
			ka = 0
			ka = {value = ka}
			Va = nil
			Va = {value = Va}
			X = {value = X}
			X.value = fn_A()
			ua = {value = ua}
			ua.value = fn_bd()
			ca = {value = ca}
			ca.value = fn_ca({Va, Xa, X, ma, ka})
			Ba = {value = Ba}
			Ba.value = fn_r({Va, Xa, ua, ma, ka})
			hb = {value = hb}
			hb.value, i, B = fn_D({ma, q, Ba, P, Va, ca}), q.value.CharacterAdded, fn_yc({ma, P, Ba, ca})
			F, i = i, i.Connect
		elseif Ra == 790 then
			_a = _a(ya, b)
			_a = {value = _a}
			ya = nil
			ya = {value = ya}
			b = 0
			b = {value = b}
			Ga = false
			Ga = {value = Ga}
			Ra, Fa = 941, 4
			Fa = {value = Fa}
			V = 12
			V = {value = V}
			l = {value = l}
			l.value = fn_cb()
			u = {value = u}
			u.value = fn_C({q})
			La = {value = La}
			La.value = fn_wd({u})
			Y = {value = Y}
			Y.value = fn_aa()
			h = {value = h}
			h.value = fn_na()
			a = {value = a}
			a.value = fn_fd({q})
			y = {value = y}
			y.value = fn_wc({s, a, l, W, q})
			O = {value = O}
			O.value = fn_ac({y, W})
			K = {value = K}
			ga, D, K.value, oa = ipairs, E.value, fn_Uc({qa}), E.value.GetPlayers
		elseif Ra == 791 then
			gb = gb(T)
			eb.Title = gb
			Ra, gb, T = (Ra + (-378)), up[3].value, "strafeSpeedDesc"
		elseif Ra >= 792 and Ra <= 793 then
			ua = ua(ca)
			Ra, Ba, ca = 740, "Wins", ma.value
		elseif Ra >= 794 and Ra <= 799 then
			Va = Va(X)
			ka.Title = Va
			Va = ""
			Ra, ka.Desc = 333, Va
			Va = "box"
			ka.Image = Va
			Va = 28
			ka.ImageSize = Va
			Va = "White"
			ka.Color = Va
			ma, P = ma.Paragraph, ma
		elseif Ra == 800 then
			Ra = 691
			P(ka, Va)
			P, Va, ca, ua = va.Info, {}, "yourUsername", up[3].value
		elseif Ra >= 801 and Ra <= 805 then
			Ra = 172
			qa(x)
			qa, o, Ca, xa = va.Other, up[3].value, "newDanceSystem", {}
		elseif Ra >= 806 and Ra <= 808 then
			m(wa, Sa)
			wa, Sa = {}, true
			wa.tpOnClose = Sa
			Sa = false
			wa.hideBody = Sa
			wa.noclipA = Sa
			wa.flyA = Sa
			wa.shiftLockA = Sa
			Sa = 16
			wa.gSpeed = Sa
			Sa = 50
			wa.gJump = Sa
			m = wa
			m = {value = m}
			wa = false
			wa = {value = wa}
			Sa = nil
			Ra, Sa = 1022, {value = Sa}
			bb = nil
			bb = {value = bb}
			W = nil
			W = {value = W}
			s = nil
			s = {value = s}
			_a = nil
			_a = {value = _a}
			ya = nil
			ya = {value = ya}
			Ga = {}
			b = Ga
			b = {value = b}
			Ga = nil
			Ga = {value = Ga}
			Fa = nil
			Fa = {value = Fa}
			V = nil
			V = {value = V}
			l = nil
			l = {value = l}
			La, u = fn_wb({q, l}), pcall
		elseif Ra == 809 then
			ka = ka(Va, X)
			ka = {value = ka}
			Ra, ka[2] = 232, ka
			ua, ca, Va = {}, "", va.Info
			ua.Title = ca
			X, Va = Va, Va.Divider
		elseif Ra == 810 then
			Ya = Ya(r)
			fb.Desc = Ya
			Ya = false
			fb.Value = Ya
			Ra, Ya = 1017, "xlarge"
			fb.Size = Ya
			Ya = fn_tb({ca, a, cb[2], aa})
			fb.Callback = Ya
			c, v = v, v.Toggle
		elseif Ra >= 811 and Ra <= 814 then
			Ra = 595
			ka(Va, X)
			ca, X, ua, ka = "updateLogExtra", {}, up[3].value, va.Config
		elseif Ra >= 815 and Ra <= 816 then
			ua = ua(ca)
			X.Desc = ua
			Ra, ua = (1038 - Ra), "sparkles"
			X.Image = ua
			ua = 22
			X.ImageSize = ua
			ca = Color3
			ua, ca = ca.fromHex, "#5AD1FF"
		elseif Ra == 817 then
			Va = Va(X)
			ka.Title = Va
			Ra, X, Va = (Ra + 146), "speedDesc", up[3].value
		elseif Ra == 818 then
			Ra, ua = 286, ua(ca)
			X.Desc = ua
			ua = "settings"
			X.Image = ua
			ua = 22
			X.ImageSize = ua
			ca = Color3
			ua, ca = ca.fromHex, "#B183FF"
		elseif Ra == 819 then
			Ra, x = 644, x(xa)
			ba[1], ba[2] = qa, x
			Ta = ba
			B.Values = Ta
			Ta, ba = up[3].value, "speed1"
		elseif Ra == 820 then
			ga = ga(oa)
			K.Title = ga
			K.Values = a
			ga = a[1]
			K.Value = ga
			ga = "xlarge"
			K.Size = ga
			ga = fn_Xd({P})
			Ra, K.Callback = (1340 - Ra), ga
			y, O = y.Dropdown, y
		elseif Ra >= 821 and Ra <= 823 then
			Ra = 228
			c(fb, Ya)
		elseif Ra >= 824 and Ra <= 827 then
			eb = eb(gb, T, f)
			G.Torso = eb
			gb = Vector3
			gb, Ra, T, eb = 1, 943, 2, gb.new
			f = gb
		elseif Ra >= 828 and Ra <= 841 then
			Ta = Ta(ba)
			B.Desc = Ta
			Ta = "feather"
			B.Image = Ta
			Ra, Ta = 698, 28
			B.ImageSize = Ta
			Ta = "White"
			B.Color = Ta
			i, F = i.Paragraph, i
		elseif Ra == 842 then
			Ra, Ta = (Ra + 152), Ta(ba)
			B.Desc = Ta
			x, qa, ba = "speed1", up[3].value, {}
		elseif Ra == 843 then
			Va = Va(X)
			ka.Desc = Va
			Va = "eye"
			ka.Image = Va
			Va = 28
			ka.ImageSize = Va
			Va = "White"
			ka.Color = Va
			Ra, ma, P = 322, ma.Paragraph, ma
		elseif Ra == 844 then
			Va = Va(X)
			Ra, ka.Title = 843, Va
			Va, X = up[3].value, "visualDesc"
		elseif Ra >= 845 and Ra <= 846 then
			Ca = Ca(m)
			o.Desc = Ca
			Ca = false
			Ra, o.Value = (Ra + (-210)), Ca
			Ca = "xlarge"
			o.Size = Ca
			Ca = fn_Fc({ba, cb[2], Na, cb[3], q, qa})
			o.Callback = Ca
			x, xa = x.Toggle, x
		elseif Ra >= 847 and Ra <= 849 then
			Ra = 457
			K(ga, oa)
			D, oa, K = "TpOnCloseToggle", {}, va.Movement
			oa.Flag = D
			aa, D = "tpOnClose", up[3].value
		elseif Ra == 850 then
			fb = fb(Ya)
			c.Title = fb
			Ra, fb, Ya = (253300 / Ra), up[3].value, "bombTimerLimitDesc"
		elseif Ra >= 851 and Ra <= 853 then
			eb = eb(gb, T, f)
			Ra, G["Left Leg"] = (570657 / Ra), eb
			gb = Vector3
			gb, eb = 0.25, gb.new
			T = gb
			f = T
		elseif Ra >= 854 and Ra <= 856 then
			G = G(eb)
			la.Desc = G
			G = false
			la.Value = G
			Ra, G = (248240 / Ra), "xlarge"
			la.Size = G
			G = fn_x({M})
			la.Callback = G
			Qa, ib = Qa.Toggle, Qa
		elseif Ra >= 857 and Ra <= 860 then
			Qa(ib, la)
			Qa, la, G = va.Movement, {}, "AutoHoldTimerInput"
			Ra, la.Flag = (Ra + 72), G
			G, eb = up[3].value, "autoHoldTimer"
		elseif Ra == 861 then
			Ma = Ma(Pa, ja, Ua)
			Ea.Color = Ma
			_b, Ra, g = g, (Ra + (-541)), g.Paragraph
		elseif Ra >= 862 and Ra <= 864 then
			K = K(ga, oa)
			w.value.GhostJumpInput = K
			ma = false
			ma = {value = ma}
			P = nil
			P = {value = P}
			ka = true
			ka = {value = ka}
			Ra, ka[2] = (600480 / Ra), ka
			Va = 0
			Va = {value = Va}
			X = {value = X}
			X.value, ca, Ba = fn_fb({q}), {}, nil
			ca.arena = Ba
			Ba = nil
			ca.side = Ba
			Ba = 0
			ca.time = Ba
			ua = ca
			ua = {value = ua}
			ca = {value = ca}
			ca.value = fn_Cb({ua, q})
			Ba = {value = Ba}
			Ba.value = fn_L({ca})
			hb = {value = hb}
			hb.value = fn_xa()
			i = {value = i}
			i.value = fn_sd({E, q, hb, Ba})
			F = {value = F}
			F.value, B = fn_O(), 0
			B = {value = B}
			Ta, qa = Xa.value.RenderStepped, fn_rb({ma, F, Ba, P, hb, i, B, ka, X, Va, E})
			Ta, ba = Ta.Connect, Ta
		elseif Ra == 865 then
			D = D(aa)
			oa.Title = D
			Ra, D = 256, m.value.noclipA
			oa.Value = D
			D = "xlarge"
			oa.Size = D
			D = fn_Vd({m})
			oa.Callback = D
			ga, K = K, K.Toggle
		elseif Ra >= 866 and Ra <= 869 then
			o = o(Ca)
			xa.Desc = o
			o = "bone"
			xa.Icon = o
			o = false
			xa.Value = o
			o = "xlarge"
			xa.Size = o
			o = fn_uc({hb, q, cb[2], ba, cb[3], Ta})
			Ra, xa.Callback = (312840 / Ra), o
			x, qa = qa, qa.Toggle
		elseif Ra >= 870 and Ra <= 872 then
			O(K, ga)
			O = nil
			O = {value = O}
			Ra, K = (1375 - Ra), {value = K}
			K.value, v, aa, ga, oa, c = fn_kc({q}), up[3].value, {}, fn_ma({q, E}), va.Teleport, "savePosition"
		elseif Ra >= 873 and Ra <= 875 then
			Ta = Ta(ba)
			Ra, B.Title = (736750 / Ra), Ta
			Ta, ba = up[3].value, "speedTypeDesc"
		elseif Ra >= 876 and Ra <= 877 then
			D = D(aa)
			oa.Desc = D
			D = false
			Ra, oa.Value = 402, D
			D = "xlarge"
			oa.Size = D
			D = fn_zb({O, y, wa, cb[2], a, bb, Sa, cb[3]})
			oa.Callback = D
			K, ga = K.Toggle, K
		elseif Ra >= 878 and Ra <= 880 then
			Va = Va(X)
			Ra, ka.Title = (372240 / Ra), Va
			ua, qa, hb, F, X, x, Ba, i, ba, ca, Ta, B = "داكن 🌙", "منتصف الليل 🌙", "نباتي 🌿", "نيلي 🔵", {}, "قرمزي 🩸", "وردي 🌸", "أحمر 🔴", "زمردي 💚", "فاتح ☀️", "بنفسجي 🟣", "سماء ☁️"
			X[1], X[2], X[3], X[4], X[5], X[6], X[7], X[8], X[9], X[10], X[11] = ua, ca, Ba, hb, i, F, B, Ta, ba, qa, x
			Va = X
			ka.Values = Va
			Va = "داكن"
			ka.Value = Va
			Va = "xlarge"
			ka.Size = Va
			Va = fn_pa({cb[2]})
			ka.Callback = Va
			ma, P = ma.Dropdown, ma
		elseif Ra >= 881 and Ra <= 888 then
			hb = hb(i)
			B = _G
			B, F = "Arabic", B.SelectedLanguage
			i = (F == B)
			Ra = ((i and (62)) or (83))
		elseif Ra >= 889 and Ra <= 892 then
			Ba = Ba(hb)
			ca.Desc = Ba
			Ba = false
			Ra, ca.Value = (581406 / Ra), Ba
			Ba = "xlarge"
			ca.Size = Ba
			Ba = fn_wa({ta, Va})
			ca.Callback = Ba
			X, ua = X.Toggle, X
		elseif Ra == 893 then
			Ra = (Ra + (-13))
			ma(P, ka)
			ka, Va, ma = {}, "SelectThemeDropdown", va.Config
			ka.Flag = Va
			Va, X = up[3].value, "selectTheme"
		elseif Ra == 894 then
			O = O(K, ga)
			w.value.ShowArenaToggle = O
			Ra, O = 315, va.Teleport
			O, K = O.Divider, O
		elseif Ra == 895 then
			la = la(G)
			Ra, ib.Title = (Ra + (-527)), la
			G, la = "powerJumpForceDesc", up[3].value
		elseif Ra == 896 then
			ua = ua(ca)
			ca = identifyexecutor
			Ra = ((ca and (6)) or (1150 - Ra))
		elseif Ra >= 897 and Ra <= 900 then
			hb(i, F)
			B, hb, F = "HeadlessToggle", va.Other, {}
			F.Flag = B
			B, Ra, Ta = up[3].value, (Ra + (-441)), "headless"
		elseif Ra == 901 then
			G = G(eb)
			Ra, la.Desc = (464015 / Ra), G
			G, eb = tostring, V.value
		elseif Ra == 902 then
			Ra, x = (510532 / Ra), x(xa)
			qa.Title = x
			x, xa = up[3].value, "autoBackshotDesc"
		elseif Ra >= 903 and Ra <= 904 then
			ua = ua(ca, Ba)
			ua = {value = ua}
			Ra, ua[2] = (1419 - Ra), ua
			hb, i, ca = {}, "", va.Info
			hb.Title = i
			Ba, ca = ca, ca.Divider
		elseif Ra == 905 then
			Sa = Sa(bb)
			wa.Desc = Sa
			Sa = false
			wa.Value = Sa
			Sa = "xlarge"
			wa.Size = Sa
			Sa = fn_T({ua, o, hb, cb[2], cb[3]})
			Ra, wa.Callback = (Ra + (-507)), Sa
			Ca, m = Ca.Toggle, Ca
		elseif Ra == 906 then
			ua(ca, Ba)
			ua = false
			ua = {value = ua}
			ca = false
			ca = {value = ca}
			Ba = false
			Ba = {value = Ba}
			hb = nil
			hb = {value = hb}
			i = nil
			i = {value = i}
			F = false
			F = {value = F}
			Ta = {}
			B = Ta
			B = {value = B}
			ba = {}
			Ta = ba
			Ta = {value = Ta}
			ba = {value = ba}
			o, x, ba.value = {}, {}, fn_X({q})
			xa = o
			x.enemies = xa
			xa = nil
			x.arena = xa
			xa = 0
			x.time = xa
			qa = x
			qa = {value = qa}
			x = {value = x}
			x.value = fn_Ba({qa, q})
			xa = {value = xa}
			xa.value = fn_cd()
			o = {value = o}
			o.value = fn_xc()
			Ca = {value = Ca}
			Ca.value = fn_Bb({q})
			m = {value = m}
			m.value = fn_Sb()
			wa = {value = wa}
			wa.value = fn_fa({m})
			Sa = {value = Sa}
			Sa.value, bb = fn_Ub(), false
			bb = {value = bb}
			W = nil
			W = {value = W}
			s = {value = s}
			s.value = fn_Ca({W, ba, q, bb, wa, Ca, x, Sa, Xa})
			_a = {value = _a}
			_a.value = fn_w({q})
			ya = {value = ya}
			ya.value = fn_kd()
			b = {value = b}
			b.value = fn_Na({q, _a, ya})
			Ga = {value = Ga}
			Fa, Ga.value = false, fn_tc({hb, F, ua, i})
			Fa = {value = Fa}
			V = 5
			V = {value = V}
			l = {value = l}
			l.value = fn_Fb({q})
			u = {value = u}
			u.value = fn_ub({l})
			La = {value = La}
			La.value = fn_Wd({ua, F, Fa, xa, V, hb, u, Ga, q, Ca, x, i, ba, o})
			Y = {value = Y}
			Y.value = fn_Cc({q, ca, F, wa, x, ba})
			h = {value = h}
			h.value = fn_da({ca, ba, F, wa, x, q, b})
			a = {value = a}
			a.value = fn_hd({h, Y})
			y = {value = y}
			y.value = fn_ob({y})
			O = {value = O}
			O.value = fn_ec({B, Ta})
			K = {value = K}
			K.value = fn_ed({B, Ta})
			ga = {value = ga}
			ga.value = fn_ua({B, Ta})
			oa = {value = oa}
			oa.value = fn_Rc({Ta})
			D = {value = D}
			aa, fb, D.value, c = va.ProXFeatures, "AutoPassBombToggle", fn_Ad({Ba, y, ga, oa, O, B}), {}
			c.Flag = fb
			Ra, fb, Ya = (1450 - Ra), up[3].value, "autoPassBomb"
		elseif Ra == 907 then
			i = i(F, B)
			Ra, w.value.SpeedLevelInput = (1853 - Ra), i
			i, B, Ta = va.Movement, {}, "EnableSpeedToggle"
			B.Flag = Ta
			Ta, ba = up[3].value, "enableSpeed"
		elseif Ra == 908 then
			Ra, gb = 374, gb(T)
			eb.Desc = gb
			T, gb = ua.value, tostring
		elseif Ra == 909 then
			M = M(Qa, ib)
			w.value.PowerJumpForceInput = M
			ib, Qa = 1, {}
			Qa[0] = ib
			ib = 2
			Qa[1] = ib
			ib = 3
			Qa[2] = ib
			ib = 4
			Qa[3] = ib
			ib = 5
			Qa[4] = ib
			ib = 6
			Qa[5] = ib
			ib = 7
			Qa[6] = ib
			ib = 8
			Qa[7] = ib
			ib = 9
			Qa[8] = ib
			ib = 10
			Qa[9] = ib
			ib = 11
			Qa[10] = ib
			M = Qa
			M = {value = M}
			gb, H, la, T, f, G, ib, ra, eb = "Left Arm", "HumanoidRootPart", "Head", "Right Leg", "Left Leg", "Torso", {}, "FakeRoot", "Right Arm"
			ib[1], ib[2], ib[3], ib[4], ib[5], ib[6], ib[7], ib[8] = la, G, eb, gb, T, f, ra, H
			Qa = ib
			Qa = {value = Qa}
			la, eb, G, H, T, f, ra, gb = {}, "Torso", "Head", "FakeRoot", "Left Arm", "Right Leg", "Left Leg", "Right Arm"
			la[1], la[2], la[3], la[4], la[5], la[6], la[7] = G, eb, gb, T, f, ra, H
			ib = la
			ib = {value = ib}
			G, gb = {}, Vector3
			T, gb, eb = 1, 2, gb.new
			Ra, f = (Ra + (-593)), T
		elseif Ra >= 910 and Ra <= 914 then
			Ra = 283
			i(F, B)
			Ta, i, B, ba = up[3].value, va.Movement, {}, "flightFeatures"
		elseif Ra == 915 then
			wa(Sa, bb)
			wa = false
			wa = {value = wa}
			Sa = 3
			Sa = {value = Sa}
			bb = nil
			bb = {value = bb}
			W = "idle"
			Ra, W = 194, {value = W}
			s = nil
			s = {value = s}
			b, _a, Ga = {}, va.Teleport, ""
			b.Title = Ga
			_a, ya = _a.Divider, _a
		elseif Ra >= 916 and Ra <= 918 then
			Ra, K = 369, K(ga, oa)
			w.value.GhostSpeedInput = K
			D, K, oa = "GhostJumpInput", va.Movement, {}
			oa.Flag = D
			aa, D = "ghostJump", up[3].value
		elseif Ra >= 919 and Ra <= 920 then
			gb = gb(T)
			Ra, eb.Value = (1170 - Ra), gb
			gb = "xlarge"
			eb.Size = gb
			gb = fn_hb({ca, cb[2], cb[3]})
			eb.Callback = gb
			la, G = la.Input, la
		elseif Ra >= 921 and Ra <= 929 then
			D = D(aa)
			oa.Title = D
			D = ""
			oa.Desc = D
			D = "settings"
			oa.Image = D
			D = 24
			oa.ImageSize = D
			Ra, aa = 500, Color3
			aa, v, D, c = 150, 50, aa.fromRGB, 200
		elseif Ra == 930 then
			G = G(eb)
			Ra, la.Title = (Ra + 90), G
			eb, G = "autoHoldTimerDesc", up[3].value
		elseif Ra == 931 then
			oa(D, aa)
			Ra, v, c, oa, aa = (375193 / Ra), up[3].value, "goToSaved", va.Teleport, {}
		elseif Ra == 932 then
			y = y(O)
			a.Title = y
			Ra, y, O = (341112 / Ra), up[3].value, "autoStreakDesc"
		elseif Ra == 933 then
			Va = Va(X)
			ka.Desc = Va
			Va = "eye"
			ka.Image = Va
			Va = 28
			Ra, ka.ImageSize = (410520 / Ra), Va
			P, ma = ma, ma.Paragraph
		elseif Ra == 934 then
			Ra, G = 507, G(eb)
			la.Desc = G
			G = false
			la.Value = G
			G = "xlarge"
			la.Size = G
			G = fn_id({bb})
			la.Callback = G
			Qa, ib = Qa.Toggle, Qa
		elseif Ra == 935 then
			i = i(F)
			hb.Title = i
			i = fn_Wb({cb[2], cb[3], q, Q})
			Ra, hb.Callback = (434775 / Ra), i
			ca, Ba = ca.Button, ca
		elseif Ra >= 936 and Ra <= 941 then
			Ra, oa = 255, pack(oa(D))
		elseif Ra >= 942 and Ra <= 943 then
			eb = eb(gb, T, f)
			Ra, G["Right Arm"] = (1720 - Ra), eb
			gb = Vector3
			T, eb, gb = 2, gb.new, 1
			f = gb
		elseif Ra >= 944 and Ra <= 946 then
			Ta = Ta(ba)
			Ra, B.Title = (736934 / Ra), Ta
			Ta, ba = up[3].value, "speedDesc2"
		elseif Ra == 947 then
			Ra, ya = (1400 - Ra), ya(b)
			_a.name = ya
			ya = "182436935"
			_a.id = ya
			Ga, b, s, ya = "wave", up[3].value, _a, {}
		elseif Ra == 948 then
			Ra, i = (863628 / Ra), i(F, B)
			w.value.EnableSpeedToggle = i
			i, B, Ta = va.Movement, {}, ""
			B.Title = Ta
			F, i = i, i.Divider
		elseif Ra >= 949 and Ra <= 952 then
			ua = ua(ca)
			Ra, X.Title = (777918 / Ra), ua
			ca, ua = "updateLogCoreDesc", up[3].value
		elseif Ra == 953 then
			xa = xa(o)
			x.Title = xa
			xa = "square"
			x.Icon = xa
			xa = "xlarge"
			x.Size = xa
			Ra, xa = (Ra + 48), fn_La({i, Ta})
			x.Callback = xa
			ba, qa = ba.Button, ba
		elseif Ra >= 954 and Ra <= 955 then
			Ra, G = (1856 - Ra), G(eb)
			la.Title = G
			G, eb = up[3].value, "autoHoldDistanceDesc"
		elseif Ra >= 956 and Ra <= 961 then
			ma(P, ka)
			Ra, P, ma = (1720 - Ra), fn_nc(), pcall
		elseif Ra == 962 then
			qa(x, xa)
			qa = false
			qa = {value = qa}
			x = "182435998"
			x = {value = x}
			xa = nil
			xa = {value = xa}
			o = nil
			o = {value = o}
			Ca = nil
			Ra, Ca = (Ra + (-554)), {value = Ca}
			m = false
			m = {value = m}
			Sa, _a, W, s = {}, "dance1", {}, up[3].value
		elseif Ra >= 963 and Ra <= 964 then
			Va = Va(X)
			ka.Desc = Va
			Va = "zap"
			ka.Image = Va
			Va = 28
			ka.ImageSize = Va
			Ra, Va = 789, "White"
			ka.Color = Va
			P, ma = ma, ma.Paragraph
		elseif Ra == 965 then
			gb = gb(T)
			eb.Title = gb
			Ra, T, gb = 999, "reactionDelayDesc", up[3].value
		elseif Ra == 966 then
			hb = hb(i)
			Ba.Desc = hb
			hb = false
			Ba.Value = hb
			hb = "xlarge"
			Ba.Size = hb
			hb = fn_Ed({ma, Va, cb[3], X, P, cb[2]})
			Ra, Ba.Callback = 275, hb
			ca, ua = ua, ua.Toggle
		elseif Ra >= 967 and Ra <= 970 then
			r(J, za)
			r = {value = r}
			J, r.value, Ra, jb = workspace, fn_W({i, F, x, hb, xa, ya, W, B}), (1283 - Ra), "Arenas"
			J, za = J.FindFirstChild, J
		elseif Ra == 971 then
			bb = bb(W)
			Ra, Sa.Title = (1677 - Ra), bb
			bb, W = up[3].value, "invisibleModeDesc"
		elseif Ra == 972 then
			Ra, Ba = (Ra + (-681)), Ba(hb)
			F, i = E.value, E.value.GetPlayers
		elseif Ra == 973 then
			b = b(Ga)
			ya.Desc = b
			b = "user-round"
			ya.Image = b
			b = 26
			Ra, ya.ImageSize = 356, b
			Ga = Color3
			Ga, b = "#7C9CFF", Ga.fromHex
		elseif Ra == 974 then
			g(_b, Ea)
			Ea, Ra, g, _b = E.value, 223, ipairs, E.value.GetPlayers
		elseif Ra == 975 then
			Ra, Va = 551, Va(X)
			ka.IconColor = Va
			ma, P = ma.Tab, ma
		elseif Ra >= 976 and Ra <= 981 then
			o = o(Ca, m, wa)
			Ra, xa.Color = (1940 - Ra), o
			x, qa = qa, qa.Paragraph
		elseif Ra == 982 then
			ca(Ba, hb)
			Ra, Ba, ca = 165, fn_Hd({P, cb[3], Va, ma, E, ua, A, ka}), spawn
		elseif Ra == 983 then
			Ra = 399
			P(ka, Va)
			ca, P, ua, Va = "accountAge", va.Info, up[3].value, {}
		elseif Ra == 984 then
			ga = ga(oa)
			K.Title = ga
			Ra, ga = 199, i
		elseif Ra >= 985 and Ra <= 988 then
			Ra, Ga = (298376 / Ra), Ga(Fa)
			b.name = Ga
			Ga = "128853357"
			b.id = Ga
			Fa, ya, Ga, V = up[3].value, b, {}, "laugh"
		elseif Ra >= 989 and Ra <= 992 then
			Ta = Ta(ba)
			Ra, B.Title = (1526 - Ra), Ta
			ba, Ta = "speedDesc2", up[3].value
		elseif Ra >= 993 and Ra <= 994 then
			Ra, qa = 819, qa(x)
			x, xa = up[3].value, "speed2"
		elseif Ra == 995 then
			a = a(y, O)
			w.value.AutoJoinToggle = a
			O = _G
			y, O = O.SelectedLanguage, "Arabic"
			a = (y == O)
			Ra = ((a and (112)) or (1060 - Ra))
		elseif Ra == 996 then
			Ra, b = 788, b(Ga)
			ya.Desc = b
			b = false
			ya.Value = b
			b = "xlarge"
			ya.Size = b
			b = fn_G({qa, W, m, xa, Ca})
			ya.Callback = b
			_a, s = s, s.Toggle
		elseif Ra >= 997 and Ra <= 999 then
			gb = gb(T)
			eb.Desc = gb
			gb = 0.1
			eb.Step = gb
			T, f = {}, 0
			T.Min = f
			f = 1
			T.Max = f
			f = 0
			T.Default = f
			gb = T
			eb.Value = gb
			Ra, gb = 1011, "xlarge"
			eb.Size = gb
			gb = fn_v({Ta, cb[2], cb[3]})
			eb.Callback = gb
			la, G = la.Slider, la
		elseif Ra == 1000 then
			oa = oa()
			ga = oa[1]
			Ra, K.Value = 300, ga
			ga = "xlarge"
			K.Size = ga
			ga = fn_y({ka})
			K.Callback = ga
			O, y = y, y.Dropdown
		elseif Ra == 1001 then
			Ra = 626
			ba(qa, x)
			x, xa, ba = {}, "", va.Movement
			x.Title = xa
			qa, ba = ba, ba.Divider
		elseif Ra == 1002 then
			F = F(B)
			i.Title = F
			B, Ra, F = "antiLagDesc", 148, up[3].value
		elseif Ra == 1003 then
			G = G(eb)
			la.Title = G
			eb, Ra, G = "pinAutoButtonDesc", 934, up[3].value
		elseif Ra == 1004 then
			Ra, wa = 915, wa(Sa, bb)
			w.value.AntiAfkToggle = wa
			bb, W, wa = {}, "", va.Teleport
			bb.Title = W
			Sa, wa = wa, wa.Divider
		elseif Ra >= 1005 and Ra <= 1009 then
			bb = bb(W)
			Sa.Desc = bb
			bb = false
			Sa.Value = bb
			Ra, bb = 489, "xlarge"
			Sa.Size = bb
			bb = fn_lc({x, Ca, xa, cb[2]})
			Sa.Callback = bb
			wa, m = m, m.Toggle
		elseif Ra == 1010 then
			Ma = Ma(Pa)
			Ea.Desc = Ma
			Ma = false
			Ra, Ea.Value = (Ra + (-746)), Ma
			Ma = "xlarge"
			Ea.Size = Ma
			Ma = fn_Md({eb, j, ta, M, db, E, na, f, G, q, gb, U, cb[2]})
			Ea.Callback = Ma
			_b, g = g, g.Toggle
		elseif Ra >= 1011 and Ra <= 1014 then
			la = la(G, eb)
			Ra, w.value.ReactionDelaySlider = (Ra + 12), la
			eb, la, gb = {}, va.Movement, ""
			eb.Title = gb
			la, G = la.Divider, la
		elseif Ra == 1015 then
			ma(P, ka)
			ma = false
			ma = {value = ma}
			Va = _G
			ka, Va = Va.SelectedLanguage, "Arabic"
			P = (ka == Va)
			Ra = ((P and (85)) or (Ra + (-885)))
		elseif Ra == 1016 then
			ua = ua(ca)
			X.Title = ua
			ua = ""
			Ra, X.Desc = 514, ua
			ua = "history"
			X.Image = ua
			ua = 28
			X.ImageSize = ua
			ca = Color3
			ca, ua = "#00FFAA", ca.fromHex
		elseif Ra == 1017 then
			v = v(c, fb)
			w.value.BombEvasionToggle = v
			fb, Ya, Ra, v = {}, "AntiFireToggle", (679356 / Ra), va.ProXFeatures
			fb.Flag = Ya
			Ya, r = up[3].value, "antiFire"
		elseif Ra == 1018 then
			Ra = 131
			s(_a, ya)
			b, Ga, s, ya = up[3].value, "skinChanger", va.Other, {}
		elseif Ra >= 1019 and Ra <= 1020 then
			Ra, G = (1685 - Ra), G(eb)
			la.Desc = G
			G, eb = tostring, Fa.value
		elseif Ra >= 1021 and Ra <= 1022 then
			u(La)
			La, Y = {}, "rbxassetid://507766388"
			La.Idle = Y
			Y = "rbxassetid://507777826"
			La.Walk = Y
			Y = "rbxassetid://507767714"
			La.Run = Y
			Y = "rbxassetid://507765000"
			La.Jump = Y
			Y = "rbxassetid://507767968"
			La.Fall = Y
			u = La
			Ra, u = (Ra + (-469)), {value = u}
			La = {value = La}
			La.value = fn_Kb({V, Fa, u})
			Y = {value = Y}
			Y.value = fn_Xa({ya, Xa})
			h = {value = h}
			h.value = fn_gd({ya})
			a = {value = a}
			a.value = fn_qb({wa, cb[3], Fa, Na, V, m, _a, Y, b, q, l, Xa, W, bb, s, cb[2], Ga, h, La})
			y = {value = y}
			O, y.value = false, fn_vd({Sa, bb, a})
			O = {value = O}
			K, D, oa = va.Movement, "InvisibleModeToggle", {}
			oa.Flag = D
			D, aa = up[3].value, "invisibleMode"
		elseif Ra >= 1023 and Ra <= 1096 then
			la(G, eb)
			T, la, gb, Ra, eb = "importantNotes", va.Movement, up[3].value, 663, {}
		elseif Ra == 1097 then
			B = B(Ta)
			Ra, F.Title = 1918, B
			B = "copy"
			F.Icon = B
			B = fn_qa({cb[2], cb[3]})
			F.Callback = B
			i = F
			hb[1] = i
			Ba = hb
			ca.Buttons = Ba
			ua, X = X, X.Paragraph
		elseif Ra >= 1098 and Ra <= 1300 then
			X(ua, ca)
			ca, Ba, hb, Ra, X = {}, up[3].value, "version", 2751, va.Credits
		elseif Ra >= 1301 and Ra <= 1345 then
			Va = Va(X)
			ka.Title = Va
			ua = _G
			X, ua = ua.SelectedLanguage, "Arabic"
			Va = (X == ua)
			Ra = ((Va and (1455 - Ra)) or (Ra + (-1155)))
		elseif Ra >= 1346 and Ra <= 1380 then
			ma(P, ka)
			Ra, ma = (4337340 / Ra), fn_Pd({L})
			P = ma
		elseif Ra >= 1381 and Ra <= 1385 then
			Ra = 132
			ka(Va, X)
		elseif Ra >= 1386 and Ra <= 1407 then
			ma(P)
			return
		elseif Ra == 1408 then
			ka(Va, X)
			ma, Ra, ka, Va, X = va.Credits, 1883, {}, up[3].value, "developerName"
		elseif Ra >= 1409 and Ra <= 1642 then
			ma(P, ka)
			Ra, P = 1391, task
			ma, P = P.spawn, fn_oc({cb[2]})
		elseif Ra == 1643 then
			X(ua, ca)
			hb, X, ca, Ra, Ba = "contactDev", va.Credits, {}, 4087, up[3].value
		elseif Ra >= 1644 and Ra <= 1659 then
			ca = pack(ca(Ba))
			Ra, X, Va = 3891, Va, Va.gsub
		elseif Ra == 1660 then
			Va = Va(X, ua, unpack(ca))
			Ra, ua, Ba, ca = (2729040 / Ra), "{online}", ka, tostring
		elseif Ra >= 1661 and Ra <= 1668 then
			ca = pack(ca(Ba))
			Ra, Va, X = 1660, Va.gsub, Va
		elseif Ra >= 1669 and Ra <= 1882 then
			ua = ua(ca)
			X.Color = ua
			ka, Ra, Va = ka.Paragraph, (2434432 / Ra), ka
		elseif Ra == 1883 then
			Va = Va(X)
			Ra, ka.Title = (4016 - Ra), Va
			X, Va = "developerDesc", up[3].value
		elseif Ra >= 1884 and Ra <= 1918 then
			Ra = (Ra + 1621)
			X(ua, ca)
			ca, hb, Ba, X = {}, "joinDiscord", up[3].value, va.Credits
		elseif Ra >= 1919 and Ra <= 2132 then
			Ba = Ba(hb)
			ca.Title = Ba
			Ra, ca.Desc = 1097, Va
			Ba = "rbxassetid://12892030103"
			ca.Image = Ba
			Ba = 100
			ca.ImageSize = Ba
			B, hb, Ta, F = up[3].value, {}, "copyInvite", {}
		elseif Ra == 2133 then
			Va = Va(X)
			ka.Desc = Va
			Va = "user"
			ka.Image = Va
			Va = 80
			Ra, ka.ImageSize = (7305525 / Ra), Va
			X = Color3
			X, Va = "#FF6B35", X.fromHex
		elseif Ra >= 2134 and Ra <= 2750 then
			ua = ua(ca)
			X.Desc = ua
			ua = "gift"
			X.Image = ua
			ua = 22
			X.ImageSize = ua
			Ra, ca = 1729, Color3
			ua, ca = ca.fromHex, "#FFB35A"
		elseif Ra >= 2751 and Ra <= 3074 then
			Ba = Ba(hb)
			ca.Title = Ba
			Ba = "tag"
			ca.Icon = Ba
			Ba = "xlarge"
			ca.Size = Ba
			Ba = fn_Jb()
			ca.Callback = Ba
			X, Ra, ua = X.Button, (4519893 / Ra), X
		elseif Ra == 3075 then
			ma(P, ka)
			Ra, P = 3655, task
			ma, P = P.wait, 4
		elseif Ra >= 3076 and Ra <= 3143 then
			P, ka = P()
			Ra, X, Va = (Ra + 736), "discordServerDesc", up[3].value
		elseif Ra >= 3144 and Ra <= 3425 then
			Va = Va(X)
			ka.Color = Va
			Ra, P, ma = (4805 - Ra), ma, ma.Paragraph
		elseif Ra >= 3426 and Ra <= 3539 then
			Ba = Ba(hb)
			Ra, ca.Title = (Ra + (-2239)), Ba
			Ba = "message-circle"
			ca.Icon = Ba
			Ba = "xlarge"
			ca.Size = Ba
			Ba = fn_Mb({cb[2], cb[3]})
			ca.Callback = Ba
			ua, X = X, X.Button
		elseif Ra >= 3540 and Ra <= 3762 then
			ma(P)
			Ra, Va, X, ka, ma = (Ra + (-2310)), up[3].value, "welcome", {}, up[2].value
		elseif Ra == 3763 then
			Ra = 3075
			X(ua, ca)
			ka, ma, P = fn_Jd(), ea.value.OnDestroy, ea.value
		elseif Ra >= 3764 and Ra <= 3890 then
			Ra, Va = (5547 - Ra), Va(X)
			Ba, ua, ca = P, "{members}", tostring
		elseif Ra == 3891 then
			Va = Va(X, ua, unpack(ca))
			Ba, X, Ra, ca, hb = up[3].value, va.Credits, 2054, {}, "discordServerTitle"
		elseif Ra >= 3892 then
			Ba = Ba(hb)
			ca.Title = Ba
			Ba = "mail"
			ca.Icon = Ba
			Ba = "xlarge"
			ca.Size = Ba
			Ba = fn_sb({cb[2], cb[3]})
			Ra, ca.Callback = 3763, Ba
			X, ua = X.Button, X
		else
			break
		end
	end
	end
end

fn_n = function(up)
	return function(i)
	local j, _, a, g, c, d
	_ = 61
	while true do
		if _ == 61 then
			d, a = up[1].value, _G
			g = a.SelectedLanguage
			c = d[g]
			j = c[i]
			_ = ((j and (202)) or (238))
		elseif _ >= 62 and _ <= 202 then
			return j
		elseif _ >= 203 then
			_, j = (48076 / _), i
		else
			break
		end
	end
	end
end

fn_l = function()
	return function()
	local a, i, c, d, l, j, g, b, k, e, _
	_ = 241
	while true do
		if _ == 20 then
			d, k = 132, 214
			_ = ((a and (232)) or 218)
		elseif _ >= 21 and _ <= 31 then
			_, b, a = 139, "FakeLag", g.Name
			a, e = a.find, a
		elseif _ >= 32 and _ <= 56 then
			_, a = 151, a(e, b)
		elseif _ == 57 then
			a, _, b = g.Name, (14079 / _), "Phantom"
			a, e = a.find, a
		elseif _ >= 58 and _ <= 79 then
			k, d = 215, 248
			_ = ((a and (20)) or (_ + 7))
		elseif _ == 80 then
			b, _, a = "InvisibleGhost", (206 - _), g.Name
			e, a = a, a.find
		elseif _ == 88 then
			_, j = 176, pack(j(c))
		elseif _ >= 89 and _ <= 126 then
			a = a(e, b)
			_ = (((k <= d) and (20)) or (80))
		elseif _ >= 127 and _ <= 132 then
			b, d, a, k = "Wind", 56, g.Name, 169
			_, a, e = 243, a.find, a
		elseif _ >= 133 and _ <= 139 then
			_, a = 73, a(e, b)
		elseif _ >= 140 and _ <= 151 then
			_ = ((a and (73)) or (4681 / _))
		elseif _ == 162 then
			a = a(e, b)
			_ = ((a and (132)) or 20)
		elseif _ >= 163 and _ <= 172 then
			a, b = g.Name, "Dance"
			_, e, a = 44, a, a.find
		elseif _ == 176 then
			i, j, c = i(unpack(j))
			i, j, c = iter(i, j, c)
			l, g = i(j, c)
			c = l
			_ = (((c == nil) and (230)) or 235)
		elseif _ >= 177 and _ <= 185 then
			a(e)
			_ = (((k <= d) and (73)) or (218))
		elseif _ == 218 then
			l, g = i(j, c)
			c = l
			_ = (((c == nil) and 230) or (235))
		elseif _ == 230 then
			return
		elseif _ >= 231 and _ <= 232 then
			e, _, a = g, 185, g.Destroy
		elseif _ == 235 then
			_, b, a, e = 162, "ScreenGui", g.IsA, g
		elseif _ == 241 then
			i, c = pairs, game
			_, j = 88, c.CoreGui
			c, j = j, j.GetChildren
		elseif _ == 243 then
			a = a(e, b)
			_ = ((a and (_ + 1)) or (57))
		elseif _ == 244 then
			_ = ((a and (151)) or (41968 / _))
		elseif _ >= 245 then
			a = a(e, b)
			_ = (((k < d) and (7657 / _)) or (60268 / _))
		else
			break
		end
	end
	end
end

fn_o = function(up)
	return function()
	local c, b, e, d, _
	_ = 180
	while true do
		if _ == 42 then
			e(b, c)
			_, b = 238, task
			b, e = 1, b.wait
		elseif _ == 63 then
			e()
			return
		elseif _ == 180 then
			b, e = "English", _G
			e.SelectedLanguage = b
			c, d, e = {}, "Language Selected", up[1].value
			c.Title = d
			d = "English language has been selected"
			_, c.Content = 42, d
			d = 3
			c.Duration = d
			b, e = e, e.Notify
		elseif _ == 238 then
			e(b)
			_, e = 63, createMainScript
		else
			break
		end
	end
	end
end

fn_p = function(up)
	return function()
	local e, b, d, _, c
	_ = 32
	while true do
		if _ == 32 then
			_, b, e = 59, "Arabic", _G
			e.SelectedLanguage = b
			e, c, d = up[1].value, {}, "تم الاختيار"
			c.Title = d
			d = "تم اختيار اللغة العربية"
			c.Content = d
			d = 3
			c.Duration = d
			e, b = e.Notify, e
		elseif _ == 59 then
			_ = 74
			e(b, c)
			b = task
			e, b = b.wait, 1
		elseif _ == 74 then
			e(b)
			_, e = 190, createMainScript
		elseif _ == 190 then
			e()
			return
		else
			break
		end
	end
	end
end

fn_m = function()
	return function()
	local e, d, b, c, _
	_ = 69
	while true do
		if _ == 66 then
			c = pack(c())
			return unpack(c)
		elseif _ == 69 then
			e, c, _, d = game, "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua", 211, true
			b, e = e, e.HttpGet
		elseif _ == 70 then
			b = b(c)
			_ = ((b and 116) or (111))
		elseif _ >= 71 and _ <= 111 then
			b = nil
			return b
		elseif _ == 116 then
			_, c = 66, b
		elseif _ == 156 then
			_, c, b = 70, e, loadstring
		elseif _ == 211 then
			e = e(b, c, d)
			_ = ((e and 156) or (111))
		else
			break
		end
	end
	end
end

fn_Xb = function()
	return function()
	return
	end
end

fn_N = function()
	return function()
	return
	end
end

fn_t = function(up)
	return function()
	local j, i, m, e, b, a, c, k, d, l, _, n
	_ = 198
	while true do
		if _ <= 0 then
			m, d = 151, 145
			_ = ((c and (206)) or (227 - _))
		elseif _ >= 1 and _ <= 114 then
			_, b = 185, table
			b, e, k = i, b.insert, a.Name
		elseif _ == 115 then
			j, c, l = j(unpack(c))
			j, c, l = iter(j, c, l)
			n, a = j(c, l)
			l = n
			_ = (((l == nil) and (_ + 97)) or (_ + 99))
		elseif _ >= 116 and _ <= 136 then
			c = "الكل"
			_ = (((d >= m) and (0)) or (18496 / _))
		elseif _ >= 137 and _ <= 197 then
			e(b, k)
			_ = (((d <= m) and (435 - _)) or (198))
		elseif _ == 198 then
			n, m, d, j = _G, 4, 125, {}
			l, n = n.SelectedLanguage, "Arabic"
			c = (l == n)
			_ = ((c and (136)) or (0))
		elseif _ >= 199 and _ <= 206 then
			j[1] = c
			j, i, l = pairs, j, game
			c = l.Players
			c, _, l = c.GetPlayers, (_ + 17), c
		elseif _ >= 207 and _ <= 212 then
			return i
		elseif _ >= 213 and _ <= 222 then
			d, m, e = 62, 95, up[1].value
			_ = (((a ~= e) and (89)) or (250))
		elseif _ == 223 then
			_, c = 115, pack(c(l))
		elseif _ >= 224 and _ <= 227 then
			c = "Everyone"
			_ = (((d > m) and (214)) or (_ + (-21)))
		elseif _ >= 228 then
			n, a = j(c, l)
			l = n
			_ = (((l == nil) and (212)) or (464 - _))
		else
			break
		end
	end
	end
end

fn_B = function(up)
	return function()
	local e, _, j, d, i, c, b, g
	_ = 224
	while true do
		if _ <= 86 then
			_ = ((j and (_ + 36)) or (_ + 43))
		elseif _ >= 87 and _ <= 121 then
			j = j(c, d)
			_ = (((e > b) and (15985 / _)) or (135))
		elseif _ == 122 then
			j, g = i.HumanoidRootPart, workspace
			d = g.WorldSpawn
			c = d.CFrame
			j.CFrame = c
			j = true
			return j
		elseif _ >= 123 and _ <= 129 then
			j = false
			return j
		elseif _ >= 130 and _ <= 135 then
			_, j, d = 171, workspace, "WorldSpawn"
			j, c = j.FindFirstChild, j
		elseif _ >= 136 and _ <= 170 then
			_ = ((j and (274 - _)) or (225 - _))
		elseif _ == 171 then
			_, j = 86, j(c, d)
		elseif _ >= 172 and _ <= 192 then
			c, j, _, d = i, i.FindFirstChild, 115, "HumanoidRootPart"
		elseif _ == 224 then
			e, b, j = 185, 164, up[1].value
			i = j.Character
			j = i
			_ = ((j and (192)) or (139))
		else
			break
		end
	end
	end
end

fn_Ga = function(up)
	return function()
	local n, j, a, l, e, i, d, m, c, _, b
	_ = 49
	while true do
		if _ <= 0 then
			c = c(l, n, a, e)
			_, j.Size = 19, c
			l = Vector3
			c, n, l = l.new, 10, 0
			a = l
		elseif _ == 1 then
			i(j)
			i = nil
			_, up[1].value = 81, i
		elseif _ >= 2 and _ <= 10 then
			c = "Any Arena"
			_ = (((d <= m) and (147 - _)) or (138 - _))
		elseif _ == 11 then
			l = l(n, a, e)
			c.TextColor3 = l
			l = 14
			c.TextSize = l
			a = Enum
			_, n = (213 - _), a.Font
			l = n.GothamBold
			c.Font = l
			l = 0
			c.TextStrokeTransparency = l
			n = Color3
			n, l = 0, n.fromRGB
			a = n
			e = a
		elseif _ >= 12 and _ <= 20 then
			c = c(l, n, a)
			j.StudsOffset = c
			c = true
			j.AlwaysOnTop = c
			j.Adornee = i
			_, l = (_ + 2), Instance
			c, l = l.new, "TextLabel"
		elseif _ == 21 then
			c = c(l)
			_, n = (58 - _), UDim2
			n, a, l = 1, 0, n.new
			b, e = 50, a
		elseif _ >= 22 and _ <= 24 then
			c = c(l, n, a)
			j.OutlineColor = c
			c = 0
			j.OutlineTransparency = c
			n = Enum
			l = n.HighlightDepthMode
			c = l.AlwaysOnTop
			_, j.DepthMode = (74 - _), c
			j.Parent = i
			c = Instance
			c, j = "BillboardGui", c.new
		elseif _ == 25 then
			i = up[1].value
			j, _, i = i, (_ + (-24)), i.Destroy
		elseif _ >= 26 and _ <= 36 then
			return
		elseif _ >= 37 and _ <= 41 then
			l = l(n, a, e, b)
			c.Size = l
			l = 1
			c.BackgroundTransparency = l
			e = _G
			a, e = e.SelectedLanguage, "Arabic"
			n = (a == e)
			_ = ((n and (184)) or (1665 / _))
		elseif _ == 42 then
			i = i(j, c)
			j = (not i)
			_ = ((j and (75 - _)) or (_ + 102))
		elseif _ >= 43 and _ <= 45 then
			_ = ((n and (210)) or (_ + 114))
		elseif _ == 49 then
			i = up[1].value
			_ = ((i and (88)) or (147))
		elseif _ >= 50 and _ <= 52 then
			j = j(c)
			c = "ArenaLabel"
			j.Name = c
			l = UDim2
			_, c, n, l = (_ + (-52)), l.new, 200, 0
			a, e = l, 50
		elseif _ >= 53 and _ <= 80 then
			c = c(l, n, a)
			j.FillColor = c
			c = 0.8
			j.FillTransparency = c
			_, l = (_ + (-55)), Color3
			c, l = l.fromRGB, 255
			n, a = l, 0
		elseif _ == 81 then
			m, n, j, d = 78, _G, up[2].value, 132
			l, n = n.SelectedLanguage, "Arabic"
			c = (l == n)
			_ = ((c and (7695 / _)) or (116))
		elseif _ >= 82 and _ <= 88 then
			j = up[1].value
			_, i = 147, j.Parent
		elseif _ >= 89 and _ <= 95 then
			_, c = 116, "أي ساحة"
		elseif _ >= 96 and _ <= 115 then
			j = workspace
			_, i, c = 42, j.Arenas, up[2].value
			i, j = i.FindFirstChild, i
		elseif _ == 116 then
			_ = ((c and (15660 / _)) or (3))
		elseif _ >= 117 and _ <= 143 then
			i, m, d = (j == c), 171, 6
			_ = ((i and (_ + 103)) or (33480 / _))
		elseif _ == 144 then
			_, c = (_ + 76), Instance
			j, c = c.new, "Highlight"
		elseif _ >= 145 and _ <= 158 then
			_ = ((i and (25)) or (_ + (-66)))
		elseif _ == 159 then
			_, n = 210, "Selected Arena\n["
		elseif _ >= 160 and _ <= 161 then
			return
		elseif _ >= 162 and _ <= 184 then
			_, n = (_ + (-139)), "الساحة المختارة\n["
		elseif _ >= 185 and _ <= 202 then
			l = l(n, a, e)
			c.TextStrokeColor3 = l
			c.Parent = j
			j.Parent = i
			return
		elseif _ >= 203 and _ <= 210 then
			b, e = "]", up[2].value
			a = (e .. b)
			l = (n .. a)
			c.Text = l
			n = Color3
			_, n, l = 11, 255, n.fromRGB
			a, e = n, 0
		elseif _ >= 211 and _ <= 237 then
			_, j = (297 - _), j(c)
			up[1].value = j
			j, c = up[1].value, "SelectedArenaESP"
			j.Name = c
			l = Color3
			l, n, c = 0, 255, l.fromRGB
			a = l
		elseif _ == 238 then
			_ = ((i and (_ + (-77))) or (352 - _))
		elseif _ >= 239 then
			j = up[3].value
			i = (not j)
			_ = (((d >= m) and (407 - _)) or (238))
		else
			break
		end
	end
	end
end

fn_Ua = function(up)
	return function()
	local i, g, b, _, j, e, d, k, l, a, c
	_ = 225
	while true do
		if _ <= 26 then
			_ = ((i and (254)) or (114 - _))
		elseif _ >= 27 and _ <= 57 then
			i(j)
			i = nil
			up[1].value = i
			_ = (((k < d) and (58)) or (140 - _))
		elseif _ == 58 then
			_, j = (1508 / _), up[1].value
			i = j.Parent
		elseif _ >= 59 and _ <= 66 then
			i, j, c = i(unpack(j))
			i, j, c = iter(i, j, c)
			l, g = i(j, c)
			c = l
			_ = (((c == nil) and (218)) or (223))
		elseif _ >= 67 and _ <= 84 then
			_, j = (5544 / _), pack(j(c))
		elseif _ >= 85 and _ <= 88 then
			j = workspace
			i = j.Arenas
			_ = ((i and (92)) or (306 - _))
		elseif _ >= 89 and _ <= 92 then
			i, c = pairs, workspace
			_, j = (_ + (-8)), c.Arenas
			j, c = j.GetChildren, j
		elseif _ >= 93 and _ <= 107 then
			l, g = i(j, c)
			c = l
			_ = (((c == nil) and (325 - _)) or (223))
		elseif _ >= 108 and _ <= 137 then
			_ = (14659 / _)
			e(b)
		elseif _ >= 138 and _ <= 217 then
			a = a(e, b)
			_ = ((a and (236)) or (107))
		elseif _ == 218 then
			return
		elseif _ >= 219 and _ <= 223 then
			e, _, b, a = g, (_ + (-27)), "ArenaLabel", g.FindFirstChild
		elseif _ == 225 then
			i, k, d = up[1].value, 114, 0
			_ = ((i and (58)) or (26))
		elseif _ >= 226 and _ <= 236 then
			b, _, e = a, 137, a.Destroy
		elseif _ >= 237 then
			_, i = (13208 / _), up[1].value
			i, j = i.Destroy, i
		else
			break
		end
	end
	end
end

fn_Rb = function(up)
	return function(i, j, c)
	local o, q, r, a, m, k, s, l, d, n, b, _, g, p
	o = 133
	while true do
		if o <= 26 then
			s, a, o, b = l, l.FindFirstChild, 103, "HumanoidRootPart"
		elseif o >= 27 and o <= 46 then
			o = ((a and (o + 47)) or (96))
		elseif o >= 47 and o <= 52 then
			o, s = 56, pack(s(b))
			r, a = r.FindFirstChild, r
		elseif o >= 53 and o <= 56 then
			r = r(a, unpack(s))
			a = (not r)
			o = ((a and (46)) or (255))
		elseif o >= 57 and o <= 93 then
			a = false
			return a
		elseif o >= 94 and o <= 96 then
			a, b = r.Hull, l.HumanoidRootPart
			b, k, s = a.Position, a.Size, b.Position
			o, m = 97, (s - b)
			n, d = math, m.Magnitude
			n, q, p, _ = k.X, n.max, k.Z, k.Y
		elseif o == 97 then
			q = q(n, _, p)
			n = 2
			q, g = n, (q / n)
			m = (g + q)
			g = (d <= m)
			return g
		elseif o >= 98 and o <= 103 then
			a = a(s, b)
			o, r = (307 - o), (not a)
		elseif o == 133 then
			r = up[1].value
			l = r.Character
			r = (not l)
			o = ((r and (204)) or (26))
		elseif o == 141 then
			a = i.Slots
			s, b, o, r = tostring, c, 52, a[j]
		elseif o >= 142 and o <= 204 then
			o = ((r and (o + 48)) or (345 - o))
		elseif o >= 205 and o <= 226 then
			s = s(b, k)
			o, a = (272 - o), (not s)
		elseif o >= 227 and o <= 252 then
			r = false
			return r
		elseif o >= 253 then
			s, o, k, b = r.FindFirstChild, (481 - o), "Hull", r
		else
			break
		end
	end
	end
end

fn_rd = function()
	return function(i, j, c)
	local _, g, a, b, e, l
	_ = 126
	while true do
		if _ <= 101 then
			g = false
			return g
		elseif _ == 102 then
			l = l(g, unpack(a))
			g = (not l)
			_ = ((g and (75)) or 138)
		elseif _ == 126 then
			g = i.Slots
			a, l, _, e = tostring, g[j], 208, c
		elseif _ == 138 then
			g, e, _, a = l.FindFirstChild, "Pad", 147, l
		elseif _ >= 139 and _ <= 143 then
			_, b, e = (_ + 109), nil, g.Parent
			a = (e ~= b)
		elseif _ == 147 then
			g = g(a, e)
			a = (not g)
			_ = ((a and (197)) or (163))
		elseif _ >= 148 and _ <= 163 then
			e, b = g.Transparency, 1
			a = (e < b)
			_ = ((a and (143)) or (252))
		elseif _ >= 164 and _ <= 207 then
			a = false
			return a
		elseif _ == 208 then
			_, a = 102, pack(a(e))
			l, g = l.FindFirstChild, l
		elseif _ >= 209 then
			return a
		else
			break
		end
	end
	end
end

fn_bb = function(up)
	return function()
	local m, y, g, e, j, s, c, r, p, k, b, w, q, i, t, o, a, u, _, v, l, x, d
	o = 24
	while true do
		if o <= 4 then
			o = (((q <= 0) and (199 - o)) or (o + 196))
		elseif o >= 5 and o <= 21 then
			t, r = i(j, c)
			c = t
			o = (((c == nil) and (143)) or (o + 57))
		elseif o == 22 then
			i, j, c = i(unpack(j))
			i, j, c = iter(i, j, c)
			t, r = i(j, c)
			c = t
			o = (((c == nil) and (143)) or (o + 50))
		elseif o == 24 then
			o, m, i, c, a = 67, 21, workspace, "Arenas", 158
			i, j = i.FindFirstChild, i
		elseif o >= 25 and o <= 30 then
			y, u, x, d = pairs, {}, "Right", "Left"
			o, u[1], u[2] = (o + 63), d, x
			s = u
		elseif o >= 31 and o <= 33 then
			_, e, p, o, l = up[2].value, d, r, 94, x
		elseif o == 34 then
			o, _ = (o + 220), _(p, e)
		elseif o >= 35 and o <= 50 then
			x, o, q = r.Slots, (12550 / o), d
			x, g = x.FindFirstChild, x
		elseif o >= 51 and o <= 55 then
			i, o, c = pairs, 226, workspace
			j = c.Arenas
			j, c = j.GetChildren, j
		elseif o >= 56 and o <= 62 then
			e = v.Data
			p = e.Player
			p, _ = up[1].value, p.Value
			o = (((_ == p) and (93 - o)) or (7750 / o))
		elseif o == 63 then
			x, g = 1, 4
			q = x
			o = (((g ~= g) and (161)) or (182 - o))
		elseif o == 67 then
			i = i(j, c)
			o = ((i and (55)) or (143))
		elseif o >= 68 and o <= 69 then
			v = v(_, unpack(p))
			_ = v
			o = ((_ and (126)) or (228))
		elseif o >= 70 and o <= 75 then
			y, o, s, b = r.FindFirstChild, (o + 4), r, "Slots"
		elseif o == 76 then
			y = y(s, b)
			o = ((y and (104 - o)) or (15))
		elseif o >= 77 and o <= 90 then
			o, p = (o + (-8)), pack(p(e))
			v, _ = v.FindFirstChild, v
		elseif o >= 91 and o <= 93 then
			y, s, b = y(s)
			y, s, b = iter(y, s, b)
			u, d = y(s, b)
			b = u
			o = (((b == nil) and (15)) or (141 - o))
		elseif o == 94 then
			_ = _(p, e, l)
			k, p, e, w, l = x, true, r, _, d
			return p, e, l, k, w
		elseif o >= 95 and o <= 119 then
			o = (((q > 0) and (o + 22)) or (14518 / o))
		elseif o >= 120 and o <= 124 then
			o = (((q ~= q) and (23790 / o)) or (4))
		elseif o == 125 then
			x = (x + q)
			o = (((q > 0) and (24500 / o)) or (238))
		elseif o == 126 then
			p, e, o, _ = v, "Data", (o + 109), v.FindFirstChild
		elseif o >= 127 and o <= 142 then
			o = (((x > g) and (302 - o)) or (122))
		elseif o >= 143 and o <= 160 then
			j, c, t, i = nil, nil, nil, false
			r = i
			return i, j, c, t, r
		elseif o == 161 then
			u, d = y(s, b)
			b = u
			o = (((b == nil) and (2415 / o)) or (8050 / o))
		elseif o >= 162 and o <= 173 then
			o = (((q ~= q) and (161)) or (34600 / o))
		elseif o >= 174 and o <= 195 then
			o = (((x < g) and (31395 / o)) or (39000 / o))
		elseif o >= 196 and o <= 199 then
			o = (((x > g) and (357 - o)) or (238))
		elseif o >= 200 and o <= 225 then
			o, _ = (o + (-123)), r.Slots
			e, p, v = x, tostring, _[d]
		elseif o == 226 then
			o, j = (o + (-204)), pack(j(c))
		elseif o >= 227 and o <= 228 then
			o = ((_ and (236)) or (254))
		elseif o >= 229 and o <= 235 then
			_ = _(p, e)
			o = (((m >= a) and (161)) or (228))
		elseif o == 236 then
			o, _, e = (o + (-202)), v.Data, "Player"
			p, _ = _, _.FindFirstChild
		elseif o >= 237 and o <= 238 then
			o = (((q <= 0) and (252)) or (411 - o))
		elseif o >= 239 and o <= 251 then
			x = x(g, q)
			o = ((x and (15813 / o)) or (161))
		elseif o == 252 then
			o = (((x < g) and (161)) or (173))
		elseif o >= 253 then
			o = ((_ and (316 - o)) or (31750 / o))
		else
			break
		end
	end
	end
end

fn_J = function(up)
	return function()
	local c, b, _, g, a, k, e, i, j, l
	_ = 14
	while true do
		if _ == 14 then
			_, i = 20, up[1].value
		elseif _ >= 15 and _ <= 17 then
			g = false
			return g
		elseif _ == 18 then
			g()
			g = true
			return g
		elseif _ == 20 then
			i, j, c, l = i()
			_ = ((i and (177)) or (16))
		elseif _ >= 21 and _ <= 172 then
			a = a(e, b, k)
			g = (not a)
			_ = ((g and (204)) or (16))
		elseif _ >= 173 and _ <= 177 then
			_, e, a, k, b = 172, j, up[2].value, l, c
		elseif _ >= 178 then
			_, g = 18, up[3].value
		else
			break
		end
	end
	end
end

fn_Qb = function(up)
	return function()
	local c, d, g, b, _, e
	_ = 153
	while true do
		if _ <= 5 then
			e = e(b, c)
			up[1].value = e
			return
		elseif _ >= 6 and _ <= 121 then
			b = up[2].value
			_, c, e = 5, fn_Ee({h[4], h[3]}), b.Heartbeat
			e, b = e.Connect, e
		elseif _ >= 122 and _ <= 143 then
			e(b)
			e = nil
			up[1].value = e
			_ = (((d <= g) and (3294 / _)) or (153))
		elseif _ == 144 then
			e = up[1].value
			e, _, b = e.Disconnect, (_ + (-22)), e
		elseif _ == 153 then
			g, d, e = 143, 89, up[1].value
			_ = ((e and (144)) or (27))
		else
			break
		end
	end
	end
end

fn_Ob = function()
	return function()
	return
	end
end

fn_nd = function(up)
	return function(i)
	local a, c, d, _, j, e
	_ = 117
	while true do
		if _ <= 104 then
			c = task
			_, j, c = 209, c.wait, 0.5
		elseif _ == 117 then
			a, c = 37, up[1].value
			j = (not c)
			_ = ((j and (181)) or (170))
		elseif _ >= 118 and _ <= 169 then
			return
		elseif _ == 170 then
			d, c = 0, up[2].value
			j = (c == d)
			_ = (((a <= d) and (_ + (-66))) or (181))
		elseif _ >= 171 and _ <= 181 then
			a, e = 123, 162
			_ = ((j and (_ + (-77))) or (_ + (-38)))
		elseif _ >= 182 and _ <= 209 then
			_ = 248
			j(c)
			c, j = i, up[3].value
		elseif _ >= 210 then
			j(c)
			_ = (((a <= e) and (143)) or (181))
		else
			break
		end
	end
	end
end

fn_dc = function(up)
	return function()
	local d, i, c, e, g, j, _, l, a, k
	_ = 243
	while true do
		if _ == 45 then
			_ = ((g and (239)) or (255))
		elseif _ == 98 then
			g = "اسمك: "
			_ = (((k > d) and 45) or 98)
		elseif _ >= 99 and _ <= 203 then
			i(j, c)
			return
		elseif _ == 204 then
			l = l(g)
			c.Title = l
			e = _G
			a, e = e.SelectedLanguage, "Arabic"
			g = (a == e)
			_ = ((g and 98) or (45))
		elseif _ >= 205 and _ <= 242 then
			e = up[3].value
			_, a = (28202 / _), e.Name
			l = (g .. a)
			c.Content = l
			l = 3
			c.Duration = l
			i, j = i.Notify, i
		elseif _ == 243 then
			g, _, k, d, l, c, i = "info", 204, 214, 78, up[2].value, {}, up[1].value
		elseif _ >= 244 then
			_, g = (60945 / _), "Name: "
		else
			break
		end
	end
	end
end

fn_cc = function()
	return function()
	local e, b, d, c, _
	_ = 34
	while true do
		if _ == 34 then
			_, c, d, e = 156, "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua", true, game
			e, b = e.HttpGet, e
		elseif _ == 84 then
			_, b = 157, b(c)
		elseif _ == 156 then
			e = e(b, c, d)
			_, c, b = 84, e, loadstring
		elseif _ == 157 then
			b = pack(b())
			return unpack(b)
		else
			break
		end
	end
	end
end

fn_Dc = function(up)
	return function(i)
	local g, l, o, k, n, m, e, j, a, d, c, b
	o = 132
	while true do
		if o == 25 then
			o, e = 134, e(b)
			m, d, k = j, tostring, ": "
		elseif o == 40 then
			j = j(c)
			c = j
			o = ((c and 138) or 116)
		elseif o == 77 then
			return
		elseif o == 78 then
			up[1].value, l = j, _G
			o, c = 170, l.AutoSettings
			c.FOLLOW_DURATION = j
			a, n, c, e = up[3].value, {}, up[2].value, "notification"
		elseif o == 116 then
			o = ((c and 78) or (77))
		elseif o == 132 then
			o, g, j, c = 40, 199, tonumber, i
		elseif o == 134 then
			d = d(m)
			b = (k .. d)
			a = (e .. b)
			o, n.Content = 175, a
			a = 1.5
			n.Duration = a
			c, l = c.Notify, c
		elseif o == 138 then
			l = 0
			c = (j > l)
			o = (((g >= l) and 116) or 138)
		elseif o == 170 then
			a = a(e)
			o, n.Title = 25, a
			e, b = up[3].value, "followDuration"
		elseif o == 175 then
			o = 77
			c(l, n)
		else
			break
		end
	end
	end
end

fn_Va = function(up)
	return function(i)
	local b, _, c, d, a, g
	_ = 134
	while true do
		if _ == 32 then
			b = true
			c, up[2].value = task, b
			_, c, b = 162, fn_te({h[1], h[2]}), c.spawn
		elseif _ == 134 then
			c, g, a = table, 93, 252
			d, _, b, c = i, 173, c.insert, up[1].value
		elseif _ == 162 then
			b(c)
			_ = (((g <= a) and (243)) or 134)
		elseif _ == 173 then
			b(c, d)
			c = up[2].value
			b = (not c)
			_ = ((b and 32) or 243)
		elseif _ == 243 then
			return
		else
			break
		end
	end
	end
end

fn_Pb = function(up)
	return function(e)
	local _, b, c
	_ = 99
	while true do
		if _ == 99 then
			_, e = 149, {value = e}
			c, b = fn_De({a[2], e}), up[1].value
		elseif _ == 149 then
			b(c)
			return
		else
			break
		end
	end
	end
end

fn_Nb = function(up)
	return function(i)
	local d, k, c, m, e, j, b, g, o, l, a, n
	o = 199
	while true do
		if o <= 15 then
			return
		elseif o >= 16 and o <= 97 then
			a = a(e)
			n.Title = a
			e, o, b = up[3].value, 98, "powerJumpForce"
		elseif o == 98 then
			o, e = (o + 79), e(b)
			d, m, k = tostring, j, ": "
		elseif o == 117 then
			l = 0
			c = (j > l)
			o = (((g > l) and 192) or (15))
		elseif o >= 118 and o <= 149 then
			c, e, up[1].value, o, n, a = up[2].value, "notification", j, (o + (-116)), {}, up[3].value
		elseif o == 150 then
			j = j(c)
			c = j
			o = ((c and 117) or 192)
		elseif o >= 151 and o <= 191 then
			d = d(m)
			b = (k .. d)
			a = (e .. b)
			n.Content = a
			a = 1.5
			n.Duration = a
			o, c, l = (427 - o), c.Notify, c
		elseif o == 192 then
			g = 183
			o = ((c and (142)) or (15))
		elseif o == 199 then
			o, j, c, g = 150, tonumber, i, 14
		elseif o >= 200 then
			c(l, n)
			o = (((g >= a) and (15)) or (192))
		else
			break
		end
	end
	end
end

fn_lb = function(up)
	return function(e)
	local b
	b = up[1].value
	b.hideBody = e
	return
	end
end

fn_jc = function()
	return function(i, j, c)
	local e, b, g, l, _, a, d, o, k, p
	o = 240
	while true do
		if o == 6 then
			a = pack(a(e))
			l, o, p = l.FindFirstChild, 86, l
		elseif o == 41 then
			b = b(k)
			k = 0.01
			e = (b < k)
			o = ((e and (241)) or (255))
		elseif o == 86 then
			l = l(p, unpack(a))
			p = l
			o = ((p and (189)) or 188)
		elseif o == 113 then
			p = false
			return p
		elseif o == 149 then
			o, b = 212, b(k)
			k = 0.01
			e = (b < k)
		elseif o >= 150 and o <= 156 then
			p = p(a, e)
			o = (((g >= _) and (o + 61)) or (188))
		elseif o == 157 then
			k = math
			d, b, k = 0.2235294117647059, k.abs, a.B
			o, k = (23393 / o), (k - d)
		elseif o == 188 then
			o = ((p and 198) or 113)
		elseif o == 189 then
			e, o, a, p = "Pad", (o + (-38)), l, l.FindFirstChild
		elseif o == 198 then
			p = l.Pad
			k, a = math, p.Color
			d, k, b = 0.3411764705882353, a.R, k.abs
			o, k = 41, (k - d)
		elseif o >= 199 and o <= 212 then
			o = ((e and (o + 37)) or (23956 / o))
		elseif o == 240 then
			p, g, _ = i.Slots, 189, 202
			e, o, l, a = c, 6, p[j], tostring
		elseif o == 241 then
			o, k = 242, math
			d, b, k = 0.7098039215686275, k.abs, a.G
			k = (k - d)
		elseif o >= 242 and o <= 248 then
			b = b(k)
			o, k = 255, 0.01
			e = (b < k)
		elseif o == 249 then
			e = true
			return e
		elseif o >= 250 then
			o = ((e and (412 - o)) or (212))
		else
			break
		end
	end
	end
end

fn_ud = function(up)
	return function(i)
	local b, n, _, a, k, c, g, r, l, j, e, m, o, q, d
	o = 210
	while true do
		if o <= 11 then
			j = false
			return j
		elseif o >= 12 and o <= 64 then
			d = d(m, g, q)
			o = ((d and (219 - o)) or (238 - o))
		elseif o == 65 then
			e = e(b, k)
			o = ((e and (306 - o)) or (9945 / o))
		elseif o >= 66 and o <= 83 then
			j = false
			return j
		elseif o >= 84 and o <= 96 then
			o = (((e < b) and (153)) or (229))
		elseif o >= 97 and o <= 110 then
			o = (((k ~= k) and (15606 / o)) or (23358 / o))
		elseif o >= 111 and o <= 121 then
			o = (((e < b) and (153)) or (102))
		elseif o == 122 then
			k, e = a, i.Slots
			e, o, b = e.FindFirstChild, (7930 / o), e
		elseif o >= 123 and o <= 134 then
			o = (((k ~= k) and (12384 / o)) or (222))
		elseif o >= 135 and o <= 150 then
			e, a, j, r = "Right", "Left", pairs, {}
			r[1], r[2] = a, e
			o, c = (o + 79), r
		elseif o == 151 then
			o = (((k <= 0) and (262 - o)) or (102))
		elseif o >= 152 and o <= 153 then
			r, a = j(c, l)
			l = r
			o = (((l == nil) and (12699 / o)) or (122))
		elseif o >= 154 and o <= 155 then
			d = true
			return d
		elseif o >= 156 and o <= 173 then
			o = (((e > b) and (153)) or (129))
		elseif o == 174 then
			e = (e + k)
			o = (((k > 0) and (o + 20)) or (o + (-23)))
		elseif o == 175 then
			o = (((k > 0) and (29400 / o)) or (22575 / o))
		elseif o >= 176 and o <= 188 then
			c = c(l, r)
			j = (not c)
			o = (((n < _) and (441 - o)) or (210))
		elseif o >= 189 and o <= 204 then
			o = (((e > b) and (29682 / o)) or (151))
		elseif o == 205 then
			l, o, r, c = i, (o + (-17)), "Slots", i.FindFirstChild
		elseif o == 210 then
			j, _, n = (not i), 200, 147
			o = ((j and (253)) or (205))
		elseif o >= 211 and o <= 214 then
			j, c, l = j(c)
			j, c, l = iter(j, c, l)
			r, a = j(c, l)
			l = r
			o = (((l == nil) and (o + (-131))) or (336 - o))
		elseif o >= 215 and o <= 228 then
			o = (((k <= 0) and (96)) or (50838 / o))
		elseif o == 229 then
			q, g, m, o, d = e, a, i, 64, up[1].value
		elseif o >= 230 and o <= 241 then
			b, e = 4, 1
			k = e
			o = (((b ~= b) and (153)) or (175))
		elseif o >= 242 then
			o = ((j and (264 - o)) or (34155 / o))
		else
			break
		end
	end
	end
end

fn_ia = function(up)
	return function(i, j)
	local s, w, l, e, _, v, a, b, g, q, p, u, t, c, o, k, d, m, r
	o = 139
	while true do
		if o <= 4 then
			o = (((r > 0) and (78)) or (o + 70))
		elseif o >= 5 and o <= 21 then
			o, b = (195 / o), pack(b(u))
			s, a = a, a.FindFirstChild
		elseif o == 22 then
			o = ((c and (237 - o)) or (241))
		elseif o >= 23 and o <= 26 then
			o = (((c < t) and (3692 / o)) or (o + 164))
		elseif o >= 27 and o <= 28 then
			c, r = i.Slots, j
			o, t, c = 92, c, c.FindFirstChild
		elseif o >= 29 and o <= 32 then
			a, s = c(t, r)
			r = a
			o = (((r == nil) and (236)) or (3424 / o))
		elseif o == 33 then
			o = ((s and (125)) or (126))
		elseif o >= 34 and o <= 38 then
			g, v = m.Data, "Player"
			q, o, g = g, (5206 / o), g.FindFirstChild
		elseif o == 39 then
			a = a(s, unpack(b))
			s = a
			o = ((s and (249)) or (o + 184))
		elseif o >= 40 and o <= 43 then
			b = (b + d)
			o = (((d > 0) and (208 - o)) or (o + 185))
		elseif o >= 44 and o <= 47 then
			o = ((g and (199 - o)) or (43))
		elseif o == 48 then
			o = (((c < t) and (6816 / o)) or (159))
		elseif o >= 49 and o <= 58 then
			o = (((b > u) and (o + (-26))) or (o + 31))
		elseif o >= 59 and o <= 60 then
			b = b(u, d)
			o = ((b and (134)) or (32))
		elseif o >= 61 and o <= 71 then
			o = ((s and (133)) or (126))
		elseif o >= 72 and o <= 74 then
			o = (((r ~= r) and (26)) or (17020 / o))
		elseif o >= 75 and o <= 78 then
			o = (((c > t) and (o + 64)) or (74))
		elseif o >= 79 and o <= 86 then
			c, e, t, l = 1, 246, 4, 53
			r = c
			o = (((t ~= t) and (142)) or (4))
		elseif o >= 87 and o <= 89 then
			o = (((d ~= d) and (170)) or (o + 94))
		elseif o >= 90 and o <= 91 then
			b = b(u, d, m)
			s = (not b)
			o = (((k <= w) and (249)) or (6461 / o))
		elseif o == 92 then
			c = c(t, r)
			o = (((e <= l) and (318 - o)) or (103))
		elseif o >= 93 and o <= 98 then
			o, g = (297 - o), i.Slots
			v, q, m = b, tostring, g[s]
		elseif o >= 99 and o <= 105 then
			o = ((c and (o + (-17))) or (142))
		elseif o == 106 then
			v, q, o, g = "Data", m, (267 - o), m.FindFirstChild
		elseif o == 107 then
			o, d, b = (6420 / o), s, i.Slots
			u, b = b, b.FindFirstChild
		elseif o >= 108 and o <= 109 then
			t = t(r, a)
			c = (not t)
			o = (((e > l) and (o + (-87))) or (153))
		elseif o >= 110 and o <= 124 then
			o = (((b < u) and (151 - o)) or (o + 120))
		elseif o == 125 then
			d = a.Data
			u = d.Player
			u, b = nil, u.Value
			s = (b == u)
			o = ((s and (150)) or (71))
		elseif o >= 126 and o <= 132 then
			c = (c + r)
			o = (((r > 0) and (18018 / o)) or (27216 / o))
		elseif o == 133 then
			return j, c
		elseif o >= 134 and o <= 136 then
			u, b = 4, 1
			d = b
			o = (((u ~= u) and (32)) or (240))
		elseif o == 137 then
			o, g = (o + 16), g(q, v)
		elseif o == 139 then
			c, l, e = (not i), 207, 238
			o = ((c and (22)) or (185))
		elseif o >= 140 and o <= 142 then
			b, e, l, c, a, s = "Right", 122, 214, pairs, {}, "Left"
			o, a[1], a[2] = 164, s, b
			t = a
		elseif o == 143 then
			o = (((c > t) and (142)) or (o + 73))
		elseif o >= 144 and o <= 147 then
			q = q(v, _, p)
			o, g = 44, (not q)
		elseif o == 148 then
			o = ((g and (38)) or (153))
		elseif o >= 149 and o <= 150 then
			o, d, u, m, b = 91, j, i, c, up[1].value
		elseif o >= 151 and o <= 153 then
			o = ((g and (24174 / o)) or (43))
		elseif o >= 154 and o <= 155 then
			return s, b
		elseif o >= 156 and o <= 157 then
			s = s(b, u)
			o = (((e > l) and (223)) or (o + (-32)))
		elseif o == 158 then
			_ = m.Data
			v = _.Player
			v, q = nil, v.Value
			g = (q == v)
			o = ((g and (226)) or (6952 / o))
		elseif o == 159 then
			o = (((r ~= r) and (o + (-17))) or (o + 31))
		elseif o >= 160 and o <= 161 then
			g = g(q, v)
			o = (((e > l) and (287 - o)) or (23828 / o))
		elseif o >= 162 and o <= 164 then
			c, t, r = c(t)
			c, t, r = iter(c, t, r)
			a, s = c(t, r)
			r = a
			o = (((r == nil) and (o + 72)) or (17548 / o))
		elseif o == 165 then
			o = (((b > u) and (o + (-133))) or (228))
		elseif o >= 166 and o <= 169 then
			s, o, u = a.Data, (o + 78), "Player"
			b, s = s, s.FindFirstChild
		elseif o == 170 then
			o = (((b < u) and (32)) or (16660 / o))
		elseif o >= 171 and o <= 176 then
			m = m(g, unpack(q))
			g = m
			o = ((g and (282 - o)) or (26048 / o))
		elseif o >= 177 and o <= 183 then
			o = (((d <= 0) and (170)) or (281 - o))
		elseif o >= 184 and o <= 189 then
			o, r, t, a = 109, i, i.FindFirstChild, "Slots"
		elseif o == 190 then
			k, s, o, w = 89, i.Slots, (950 / o), 26
			b, a, u = tostring, s[j], c
		elseif o >= 191 and o <= 199 then
			o, q = 176, pack(q(v))
			g, m = m, m.FindFirstChild
		elseif o >= 200 and o <= 215 then
			t, c = nil, nil
			return c, t
		elseif o == 216 then
			o = (((r <= 0) and (10368 / o)) or (159))
		elseif o >= 217 and o <= 223 then
			o = ((s and (168)) or (33))
		elseif o >= 224 and o <= 227 then
			q, o, _, v, p = up[1].value, (33222 / o), s, i, b
		elseif o == 228 then
			o = (((d <= 0) and (o + (-109))) or (239))
		elseif o >= 229 and o <= 235 then
			o = (((r <= 0) and (26)) or (190))
		elseif o == 236 then
			t, c = nil, nil
			return c, t
		elseif o >= 237 and o <= 239 then
			o = (((d ~= d) and (271 - o)) or (98))
		elseif o == 240 then
			o = (((d > 0) and (o + (-182))) or (89))
		elseif o >= 241 and o <= 245 then
			c, l, e = j, 95, 232
			o = ((c and (28)) or (103))
		elseif o == 246 then
			o, s = (o + (-213)), s(b, u)
		elseif o >= 247 then
			u, o, b, s = "Data", (39093 / o), a, a.FindFirstChild
		else
			break
		end
	end
	end
end

fn_Bc = function(up)
	return function(i, j, c)
	local g, m, o, d, k, q, a, b, p, n, e, l
	o = 155
	while true do
		if o <= 32 then
			o, e = 49, i.Slots
			a, e, b = e[j], tostring, c
		elseif o == 33 then
			o, p = 168, p(a, e)
			l = (not p)
		elseif o >= 34 and o <= 45 then
			a = a(e, b)
			o = (((q >= n) and (5310 / o)) or (141))
		elseif o >= 46 and o <= 49 then
			e = e(b)
			p = a[e]
			a, l = up[1].value, p.Hull
			p = a.Character
			a = p
			o = ((a and (o + 30)) or (141))
		elseif o >= 50 and o <= 69 then
			k = k(d, m, g)
			e = (b + k)
			a.CFrame = e
			o, e = 244, task
			a, e = e.wait, 0.3
		elseif o >= 70 and o <= 78 then
			a = a(e, b, k)
			return a
		elseif o == 79 then
			e, b, o, a = p, "HumanoidRootPart", (124 - o), p.FindFirstChild
		elseif o >= 80 and o <= 84 then
			l = false
			return l
		elseif o >= 85 and o <= 140 then
			o, e = (25370 / o), i.Slots
			e, a, b = tostring, e[j], c
		elseif o >= 141 and o <= 154 then
			o = ((a and (o + 62)) or (26226 / o))
		elseif o == 155 then
			o, n, q, a = 225, 99, 97, i.Slots
			p, e, b = a[j], tostring, c
		elseif o >= 156 and o <= 168 then
			o = ((l and (84)) or (30))
		elseif o >= 169 and o <= 202 then
			a = false
			return a
		elseif o == 203 then
			b, a, d = l.CFrame, p.HumanoidRootPart, Vector3
			k, m, d = d.new, 5, 0
			o, g = 69, d
		elseif o == 204 then
			p = p(a, unpack(e))
			l = (not p)
			o = ((l and (168)) or (118))
		elseif o >= 215 and o <= 224 then
			o, e = (248 - o), e(b)
			p, e = a[e], "Hull"
			a, p = p, p.FindFirstChild
		elseif o == 225 then
			o, e = 204, pack(e(b))
			a, p = p, p.FindFirstChild
		elseif o >= 226 then
			o = 71
			a(e)
			e, a, b, k = i, up[2].value, j, c
		else
			break
		end
	end
	end
end

fn_td = function(up)
	return function(i)
	local w, p, t, f, l, _, m, x, a, j, A, q, c, d, n, e, o, r, s, g, v, u, k, y
	o = 171
	while true do
		if o <= 2 then
			p, v = "Player", q.Data
			o, _, v = 179, v, v.FindFirstChild
		elseif o >= 3 and o <= 4 then
			r, y, s = r(y)
			r, y, s = iter(r, y, s)
			A, u = r(y, s)
			s = A
			o = (((s == nil) and (125 - o)) or (194 - o))
		elseif o >= 5 and o <= 15 then
			o = (((d > x) and (241)) or (203))
		elseif o == 16 then
			d, n, w, x = 1, 215, 32, 4
			g = d
			o = (((x ~= x) and (257 - o)) or (85))
		elseif o >= 17 and o <= 29 then
			o = ((_ and (197)) or (231 - o))
		elseif o == 30 then
			_ = (not c)
			o = (((m >= a) and (o + 20)) or (212))
		elseif o >= 31 and o <= 36 then
			o = (((g ~= g) and (45)) or (168))
		elseif o >= 37 and o <= 45 then
			o = (((d < x) and (241)) or (217))
		elseif o >= 46 and o <= 49 then
			u, t, c, A, r, j, d = "Left", nil, nil, {}, pairs, 0, "Right"
			o, A[1], A[2] = 4, u, d
			y = A
		elseif o >= 50 and o <= 53 then
			o = ((_ and (232)) or (10600 / o))
		elseif o == 54 then
			d = d(x, g)
			o = ((d and (70 - o)) or (241))
		elseif o >= 55 and o <= 61 then
			k, l, p, o, e = d, u, up[1].value, 146, i
		elseif o >= 62 and o <= 70 then
			t, c, o, r = i, i.FindFirstChild, (301 - o), "Slots"
		elseif o == 71 then
			v = v(_, p)
			o = (((w >= n) and (o + (-69))) or (o + 112))
		elseif o == 72 then
			f, a, p = 181, 13, q.Data
			_ = p.Player
			v = _.Value
			_ = v
			o = ((_ and (74)) or (94 - o))
		elseif o >= 73 and o <= 74 then
			o, _ = 22, v.Parent
		elseif o >= 75 and o <= 94 then
			o = (((g > 0) and (230 - o)) or (121 - o))
		elseif o >= 95 and o <= 120 then
			o, p = 209, p(e, l, k)
			_ = (not p)
		elseif o == 121 then
			return j, c, t
		elseif o >= 122 and o <= 126 then
			o = ((j and (295 - o)) or (49))
		elseif o >= 127 and o <= 144 then
			q = q(v, unpack(_))
			v = q
			o = ((v and (18669 / o)) or (o + 56))
		elseif o == 145 then
			o = (((d > x) and (241)) or (36))
		elseif o == 146 then
			p = p(e, l, k)
			_ = (not p)
			o = (((a > f) and (363 - o)) or (166))
		elseif o >= 147 and o <= 148 then
			o, p, _, v = (o + (-76)), "Data", q, q.FindFirstChild
		elseif o == 149 then
			_ = pack(_(p))
			o, v, q = (o + (-22)), q, q.FindFirstChild
		elseif o >= 150 and o <= 165 then
			o = (((g ~= g) and (37114 / o)) or (217))
		elseif o >= 166 and o <= 167 then
			a, m = 122, 167
			o = ((_ and (196 - o)) or (50))
		elseif o == 168 then
			o = (((g <= 0) and (45)) or (217))
		elseif o == 171 then
			n, j, w = 188, (not i), 177
			o = ((j and (122)) or (65))
		elseif o >= 172 and o <= 173 then
			c, t, j = nil, nil, 0
			return j, c, t
		elseif o >= 174 and o <= 178 then
			m = 241
			o = ((v and (72)) or (212))
		elseif o >= 179 and o <= 182 then
			o, v = (o + (-2)), v(_, p)
		elseif o == 183 then
			o = ((v and (366 / o)) or (o + (-6)))
		elseif o >= 184 and o <= 189 then
			o = (((d < x) and (241)) or (o + (-34)))
		elseif o == 190 then
			g, d = u, i.Slots
			o, x, d = 54, d, d.FindFirstChild
		elseif o >= 191 and o <= 202 then
			e, o, l, p, k = i, (18715 / o), u, up[1].value, d
		elseif o == 203 then
			o = (((g <= 0) and (o + (-15))) or (357 - o))
		elseif o >= 204 and o <= 209 then
			o = ((_ and (53295 / o)) or (246))
		elseif o >= 210 and o <= 212 then
			d = (d + g)
			o = (((g > 0) and (o + (-198))) or (o + (-9)))
		elseif o >= 213 and o <= 217 then
			o, v = 149, i.Slots
			p, _, q = d, tostring, v[u]
		elseif o >= 218 and o <= 235 then
			c, o, t = u, (o + (-20)), d
		elseif o == 236 then
			c = c(t, r)
			j = (not c)
			o = (((w > n) and (40356 / o)) or (o + (-114)))
		elseif o >= 237 and o <= 241 then
			A, u = r(y, s)
			s = A
			o = (((s == nil) and (121)) or (45790 / o))
		elseif o >= 242 and o <= 246 then
			_ = (not v)
			o = ((_ and (15006 / o)) or (166))
		elseif o >= 247 then
			_ = 1
			j = (j + _)
			o = (((m <= _) and (147)) or (54060 / o))
		else
			break
		end
	end
	end
end

fn_Ia = function(up)
	return function(i)
	local e, g, m, b, n, c, j, a, d, o, r, l, _, k
	o = 57
	while true do
		if o <= 10 then
			o, c = (158 - o), pack(c(l))
		elseif o >= 11 and o <= 29 then
			e = e(b, k)
			o = ((e and (153)) or (177))
		elseif o >= 30 and o <= 55 then
			c, l, j = nil, nil, nil
			return j, c, l
		elseif o == 56 then
			l, c, j = nil, nil, nil
			return j, c, l
		elseif o == 57 then
			_, n, r, o, c = 150, 140, "Arenas", 221, workspace
			c, l = c.FindFirstChild, c
		elseif o >= 58 and o <= 68 then
			l, j = workspace, pairs
			c = l.Arenas
			c, o, l = c.GetChildren, (78 - o), c
		elseif o >= 69 and o <= 108 then
			d, g, m = a, k, b
			return d, m, g
		elseif o >= 109 and o <= 126 then
			e, b, k = e(b)
			g = 1
			m = (i - g)
			d = (e == m)
			o = ((d and (o + 107)) or (145))
		elseif o >= 127 and o <= 140 then
			o, b, k, e = (o + (-111)), a, "Slots", a.FindFirstChild
		elseif o >= 141 and o <= 145 then
			o = ((d and (o + (-37))) or (314 - o))
		elseif o >= 146 and o <= 152 then
			j, c, l = j(unpack(c))
			j, c, l = iter(j, c, l)
			r, a = j(c, l)
			l = r
			o = (((l == nil) and (36)) or (140))
		elseif o == 153 then
			o, k, b = 253, a, up[1].value
		elseif o >= 154 and o <= 166 then
			o, e, b = 126, up[2].value, a
		elseif o >= 167 and o <= 169 then
			r, a = j(c, l)
			l = r
			o = (((l == nil) and (o + (-133))) or (140))
		elseif o >= 170 and o <= 177 then
			o = ((e and (o + (-11))) or (o + (-8)))
		elseif o == 221 then
			c = c(l, r)
			j = (not c)
			o = ((j and 56) or (68))
		elseif o >= 222 and o <= 233 then
			o, d = 145, b
		elseif o >= 234 then
			b = b(k)
			e = (not b)
			o = (((n < _) and (430 - o)) or (14421 / o))
		else
			break
		end
	end
	end
end

fn_rc = function(up)
	return function()
	local b, _, g, e, d
	_ = 132
	while true do
		if _ <= 111 then
			b = up[1].value
			e = b.BombEvasionToggle
			_ = ((e and (260 - _)) or (180))
		elseif _ == 112 then
			_, e, b = 127, pcall, fn_Qe({h[1]})
		elseif _ >= 113 and _ <= 127 then
			e(b)
			_ = (((d >= g) and (_ + (-106))) or (112))
		elseif _ == 132 then
			b, d, g = up[1].value, 255, 215
			e = b.AutoPassBombToggle
			_ = ((e and (112)) or (21))
		elseif _ >= 133 and _ <= 238 then
			return
		elseif _ == 239 then
			e, _, b = pcall, 251, fn_Pe({h[1]})
		elseif _ >= 240 then
			_ = (431 - _)
			e(b)
		else
			break
		end
	end
	end
end

fn_ta = function(up)
	return function()
	local g, j, e, _, b, i, d, c
	_ = 79
	while true do
		if _ == 7 then
			j = j(c, d)
			_ = (((e >= b) and (218)) or 200)
		elseif _ == 60 then
			c, _, j, d = i, 7, i.FindFirstChild, "TBDUI"
		elseif _ >= 61 and _ <= 74 then
			g = i.TBDUI
			d = g.Main
			c = d.Scorebar
			j = c.Visible
			return j
		elseif _ == 75 then
			_, j = (12675 / _), j(c, d)
		elseif _ == 79 then
			b, e, i, c = 210, 66, up[1].value, "PlayerGui"
			_, j, i = 122, i, i.FindFirstChild
		elseif _ == 84 then
			_, j = (302 - _), j(c, d)
		elseif _ >= 85 and _ <= 92 then
			j = false
			return j
		elseif _ == 122 then
			i = i(j, c)
			j = i
			_ = ((j and 60) or 200)
		elseif _ >= 123 and _ <= 178 then
			_ = ((j and (_ + (-98))) or (92))
		elseif _ == 179 then
			c = i.TBDUI
			d, j = "Scorebar", c.Main
			j, _, c = j.FindFirstChild, (_ + (-104)), j
		elseif _ == 200 then
			_ = ((j and (239)) or (218))
		elseif _ >= 201 and _ <= 218 then
			_ = ((j and (397 - _)) or (387 - _))
		elseif _ >= 219 then
			d, _, j = "Main", 84, i.TBDUI
			c, j = j, j.FindFirstChild
		else
			break
		end
	end
	end
end

fn_fc = function(up)
	return function()
	local c, b, _, e
	_ = 181
	while true do
		if _ <= 176 then
			e = e(b, c)
			up[1].value = e
			return
		elseif _ >= 177 and _ <= 180 then
			_ = (_ + 51)
			e(b)
		elseif _ == 181 then
			e = up[1].value
			_ = ((e and (210)) or (229))
		elseif _ == 210 then
			e = up[1].value
			_, b, e = 178, e, e.Disconnect
		elseif _ >= 211 then
			_, e = (405 - _), "idle"
			up[9].value, b = e, up[4].value
			c, e = fn_Ie({a[11], a[3], a[5], a[9], a[7], a[6], a[2], a[10], a[8]}), b.Heartbeat
			e, b = e.Connect, e
		else
			break
		end
	end
	end
end

fn_ka = function(up)
	return function(i)
	local b, g, _, c, d, a
	_ = 35
	while true do
		if _ <= 16 then
			_, b = 46, up[2].value
		elseif _ == 35 then
			a, g, c, d, up[1].value = 90, 238, 220, 104, i
			_ = ((i and (16)) or (211))
		elseif _ == 46 then
			b()
			_ = (((c >= d) and (158)) or (35))
		elseif _ >= 47 and _ <= 129 then
			b()
			_ = (((g >= a) and (158)) or (35))
		elseif _ >= 130 and _ <= 158 then
			return
		elseif _ >= 159 then
			_, b = (_ + (-82)), up[3].value
		else
			break
		end
	end
	end
end

fn_Jc = function(up)
	return function(i, j, c)
	local q, g, v, r, t, e, k, p, m, u, s, l, d, a, b, _, o
	o = 191
	while true do
		if o <= 0 then
			o, a = (27 - o), a(s, b, u)
		elseif o >= 1 and o <= 30 then
			u = Vector3
			m, u, b = i.Position, j.X, u.new
			d, o, m = m.Y, 55, j.Z
		elseif o == 31 then
			m, q, _ = i.CFrame, r, math
			_, v, p, o, e = d, _.clamp, 0.1, 171, 0.85
		elseif o >= 32 and o <= 46 then
			b = s
			o = (((l >= k) and (237 - o)) or (76))
		elseif o >= 47 and o <= 75 then
			b = b(u, d, m)
			u = i.Position
			s = (b - u)
			b, u = s.Magnitude, 0.01
			o = (((b < u) and (215)) or (9240 / o))
		elseif o == 76 then
			d, u, o, l, m = b, b.Dot, (183 - o), 178, s
		elseif o == 77 then
			o, b = (305 - o), a.Unit
		elseif o >= 78 and o <= 92 then
			r = r(a, unpack(s))
			a = c
			o = ((a and (15687 / o)) or (251))
		elseif o >= 93 and o <= 96 then
			return
		elseif o == 97 then
			m = 1.6
			d = (d * m)
			o = (((l < m) and (191)) or (31))
		elseif o >= 98 and o <= 126 then
			u = u(d, m)
			m, d = 0.4, up[2].value
			o = (((u < m) and (o + (-10))) or (138 - o))
		elseif o == 127 then
			l, o, k, a = 223, (o + 31), 195, CFrame
			r, b, a = a.new, Vector3, i.Position
			b, s, d = j.X, b.new, i.Position
			u, d = d.Y, j.Z
		elseif o >= 128 and o <= 153 then
			s = Vector3
			a, o, s = s.new, 0, 0
			u, b = s, s
		elseif o >= 154 and o <= 167 then
			o, s = (o + (-75)), pack(s(b, u, d))
		elseif o >= 168 and o <= 170 then
			d, u, s = 0.1, a.Magnitude, s.Unit
			b = (u > d)
			o = ((b and (77)) or (o + 60))
		elseif o == 171 then
			v = pack(v(_, p, e))
			o, m, g = (30951 / o), m.Lerp, m
		elseif o >= 172 and o <= 181 then
			m = m(g, q, unpack(v))
			i.CFrame = m
			return
		elseif o >= 182 and o <= 189 then
			a = c.MoveDirection
			o = (((l > k) and (47439 / o)) or (24003 / o))
		elseif o == 191 then
			a = up[1].value
			b, r = Enum, a.MouseBehavior
			s = b.MouseBehavior
			a = s.LockCenter
			t = (r == a)
			o = ((t and (93)) or (127))
		elseif o >= 192 and o <= 215 then
			return
		elseif o >= 216 and o <= 228 then
			l, k = 178, 243
			o = ((b and (304 - o)) or (o + (-182)))
		elseif o >= 229 then
			o = ((a and (6777 / o)) or (38403 / o))
		else
			break
		end
	end
	end
end

fn_vb = function(up)
	return function(i, j)
	local k, g, o, e, l, a, n, b, m, c
	o = 119
	while true do
		if o <= 41 then
			a, n, o, l = "HumanoidRootPart", i.value, 135, i.value.FindFirstChild
		elseif o == 50 then
			a = task
			n, o, a = a.spawn, 66, fn_ze({i, c})
		elseif o == 54 then
			c = c(l, n)
			o = ((c and 98) or 67)
		elseif o == 66 then
			o = 204
			n(a)
		elseif o == 67 then
			l, o, c, n = j, 196, j.FindFirstChildOfClass, "Part"
		elseif o == 98 then
			g, m = 25, 255
			c = {value = c}
			l = c.value
			o = ((l and (41)) or 160)
		elseif o == 119 then
			m, g = 173, 94
			o, i = 54, {value = i}
			l, n, c = j, "Handle", j.FindFirstChild
		elseif o >= 120 and o <= 159 then
			l = l(n, a)
			o = (((m > g) and (160)) or (50))
		elseif o == 160 then
			o = ((l and 189) or (204))
		elseif o == 189 then
			k = up[1].value
			b = k.Character
			e = b.HumanoidRootPart
			a, b = e.Position, i.value.HumanoidRootPart
			e = b.Position
			n = (a - e)
			l, n = n.Magnitude, 4.5
			o = (((l < n) and 50) or (204))
		elseif o == 196 then
			c = c(l, n)
			o = (((m > g) and 98) or 67)
		elseif o == 204 then
			return
		else
			break
		end
	end
	end
end

fn_Sd = function(up)
	return function()
	local s, p, l, u, o, m, j, q, t, r, a, i, c, b, d, _, e, k, g, v
	o = 5
	while true do
		if o == 5 then
			i = up[1].value
			o = ((i and (36)) or (144))
		elseif o >= 6 and o <= 16 then
			e, _ = fn_Hf({b, u}), v.InputBegan
			o, _, p = 185, _.Connect, _
		elseif o >= 17 and o <= 20 then
			t.Text = r
			t, r = up[5].value, up[9].value
			t.Parent = r
			t = false
			t = {value = t}
			a, r = nil, nil
			r = {value = r}
			a = {value = a}
			s = {value = s}
			s.value = fn_Ff({h[7], r, h[4], h[9], a})
			b = {value = b}
			b.value = fn_Ef({h[7], t, h[9], r, a})
			o, u = 207, {value = u}
			_, d, v, u.value, q = up[5].value, pairs, up[9].value, fn_Gf({t}), {}
			q[1], q[2] = v, _
			m = q
		elseif o >= 21 and o <= 26 then
			j = j(c, t, r)
			i.BackgroundColor3 = j
			j = 0.2
			i.BackgroundTransparency = j
			j = 0
			i.BorderSizePixel = j
			o, j = 79, up[11].value
			i.Visible = j
			j = up[1].value
			i.Parent = j
			j = Instance
			j, i = "UIGradient", j.new
		elseif o >= 27 and o <= 32 then
			d(m, g)
			o, m = (o + 84), up[5].value
			g, d = fn_Df({h[11], h[5], h[2], h[10], h[8], h[3], h[12]}), m.MouseButton1Click
			m, d = d, d.Connect
		elseif o >= 33 and o <= 36 then
			o, i = 54, up[1].value
			i, j = i.Destroy, i
		elseif o >= 37 and o <= 45 then
			o, c = (8815 / o), c(t)
			r = UDim
			t, r, a = r.new, 0, 12
		elseif o == 46 then
			o, t = (230 - o), t(r, unpack(a))
			a = ColorSequenceKeypoint
			b, a, r = Color3, 1, a.new
			u, b, s, d = 0, 180, b.fromRGB, 255
		elseif o >= 47 and o <= 67 then
			o = (198 - o)
			i(j)
		elseif o >= 68 and o <= 72 then
			r = r(a, s, b, u)
			t.Position = r
			r = 1
			o, t.BackgroundTransparency = 156, r
			s = Enum
			a = s.Font
			r = a.GothamBold
			t.Font = r
			a = Color3
			r, a = a.new, 1
			s, b = a, a
		elseif o == 73 then
			j = j(c, t, r, a)
			i.Size = j
			j = up[4].value
			i.Position = j
			c = Color3
			j, c = c.fromRGB, 25
			t = c
			o, r = 26, t
		elseif o >= 74 and o <= 77 then
			o, j = 211, j(c)
			t = UDim
			c, t, r = t.new, 0, 12
		elseif o >= 78 and o <= 90 then
			i = i(j)
			c = ColorSequence
			j, r, c = c.new, ColorSequenceKeypoint, {}
			t, s, r = r.new, Color3, 0
			a, o, s = s.fromRGB, (o + 20), 60
			b, u = s, 255
		elseif o == 91 then
			o, r = 20, "🔄 Auto: Stopped"
		elseif o >= 92 and o <= 99 then
			o, a = 46, pack(a(s, b, u))
		elseif o >= 100 and o <= 116 then
			d(m, g)
			return
		elseif o >= 117 and o <= 130 then
			t = t(r, a, s, b)
			c.Size = t
			r = Color3
			o, a, t, r = (o + 68), 60, r.fromRGB, 255
			s = a
		elseif o >= 131 and o <= 143 then
			o, r = (371 - o), "🔄 الأوتو: متوقف"
		elseif o == 144 then
			j = Instance
			j, o, i = "ScreenGui", 197, j.new
		elseif o >= 145 and o <= 151 then
			r = pack(r(a, unpack(s)))
			o, c[1] = 236, t
			setlist(c, 2, unpack(r))
		elseif o >= 152 and o <= 177 then
			r = r(a, s, b)
			t.TextColor3 = r
			r = 16
			t.TextSize = r
			s = _G
			a, s = s.SelectedLanguage, "Arabic"
			r = (a == s)
			o = ((r and (138)) or (o + 77))
		elseif o >= 178 and o <= 183 then
			o, m = 32, up[6].value
			d, g = m.InputChanged, fn_If({t, s})
			m, d = d, d.Connect
		elseif o == 184 then
			o, s = 151, pack(s(b, u, d))
		elseif o == 185 then
			_(p, e)
			o = (((l >= k) and (252)) or (o + (-47)))
		elseif o >= 186 and o <= 197 then
			i = i(j)
			up[1].value = i
			j, i = "PhantomXPro_Auto", up[1].value
			o, i.Name = (40582 / o), j
			c = game
			j = c.CoreGui
			i.Parent = j
			j = false
			i.ResetOnSpawn = j
			j = Instance
			i, j = j.new, "Frame"
		elseif o == 198 then
			t = t(r, a, s)
			c.BackgroundColor3 = t
			t = 0.2
			c.BackgroundTransparency = t
			t = 0
			c.BorderSizePixel = t
			t = (-1)
			o, c.ZIndex = 41, t
			t = up[9].value
			c.Parent = t
			t = Instance
			c, t = t.new, "UICorner"
		elseif o >= 199 and o <= 203 then
			t = t(r)
			up[5].value = t
			t, a = up[5].value, UDim2
			r, o, s, a = a.new, 234, (-8), 1
			u, b = s, a
		elseif o >= 204 and o <= 206 then
			i = i(j)
			up[9].value = i
			o, c, i = 73, UDim2, up[9].value
			c, t, j = 0, 130, c.new
			a, r = 50, c
		elseif o == 207 then
			d, m, g = d(m)
			d, m, g = iter(d, m, g)
			q, v = d(m, g)
			g = q
			o = (((g == nil) and (385 - o)) or (16))
		elseif o >= 208 and o <= 214 then
			o, c = (50429 / o), c(t, r)
			j.CornerRadius = c
			c = up[9].value
			j.Parent = c
			t = Instance
			c, t = t.new, "Frame"
		elseif o == 215 then
			t = t(r, a)
			o, c.CornerRadius = 203, t
			t = up[3].value
			c.Parent = t
			r = Instance
			t, r = r.new, "TextButton"
		elseif o >= 216 and o <= 233 then
			k, l = 42, 75
			o = ((r and (o + (-213))) or (o + (-142)))
		elseif o >= 234 and o <= 235 then
			o, r = 68, r(a, s, b, u)
			t.Size = r
			a = UDim2
			a, r, s = 0, a.new, 4
			u, b = s, a
		elseif o == 236 then
			j = j(c)
			o, i.Color = (o + (-159)), j
			j = 45
			i.Rotation = j
			j = up[9].value
			i.Parent = j
			c = Instance
			j, c = c.new, "UICorner"
		elseif o >= 237 and o <= 239 then
			o, c = (31070 / o), c(t)
			up[3].value = c
			r, c = UDim2, up[3].value
			t, r, a = r.new, 1, 0
			b, s = a, r
		elseif o >= 240 then
			q, v = d(m, g)
			g = q
			o = (((g == nil) and (178)) or (268 - o))
		else
			break
		end
	end
	end
end

fn_Wa = function(up)
	return function(i)
	local g, a, j, e, c, _, b, d
	_ = 89
	while true do
		if _ <= 5 then
			b, e, c = 169, 92, up[9].value
			j = (not c)
			_ = ((j and (249)) or (134))
		elseif _ >= 6 and _ <= 22 then
			_, j, d = (1224 / _), up[7].value, Color3
			a, d, g, c = 255, 0, 180, d.fromRGB
		elseif _ == 23 then
			j()
			_ = (((e < b) and (134)) or (_ + 66))
		elseif _ >= 24 and _ <= 56 then
			j, _, c = up[8].value, (3699 / _), false
			j.Visible = c
		elseif _ == 57 then
			c = "🔄 الأوتو: شغال"
			_ = (((e <= b) and (117)) or (202))
		elseif _ >= 58 and _ <= 88 then
			c = c(d, g, a)
			j.BackgroundColor3 = c
			_ = (((e > g) and (161 - _)) or (9504 / _))
		elseif _ == 89 then
			b, e, up[1].value = 222, 115, i
			j = up[1].value
			_ = ((j and (5)) or (129))
		elseif _ >= 90 and _ <= 97 then
			j.Text, e = c, 2
			j = up[7].value
			_ = ((j and (1649 / _)) or (229 - _))
		elseif _ >= 98 and _ <= 117 then
			b, e = 73, 187
			_ = ((c and (97)) or (_ + 85))
		elseif _ >= 118 and _ <= 131 then
			j = up[8].value
			_ = ((j and (_ + (-102))) or (_ + 8))
		elseif _ == 132 then
			return
		elseif _ >= 133 and _ <= 134 then
			j = up[8].value
			_ = ((j and (23584 / _)) or (132))
		elseif _ >= 135 and _ <= 137 then
			j = nil
			j, up[6].value = false, j
			up[10].value, up[2].value = j, j
			_ = (((e < b) and (132)) or (_ + 65))
		elseif _ >= 138 and _ <= 201 then
			e, c, j, b = 22, true, up[8].value, 128
			j.Visible = c
			c = up[3].value
			j.Position = c
			j, g = up[5].value, _G
			g, d = "Arabic", g.SelectedLanguage
			c = (d == g)
			_ = ((c and (57)) or (20592 / _))
		elseif _ == 202 then
			c = "🔄 Auto: Running"
			_ = (((e > b) and (97)) or (26058 / _))
		elseif _ >= 203 then
			_, j = 23, up[4].value
		else
			break
		end
	end
	end
end

fn_ad = function(up)
	return function()
	local D, u, f, m, _, w, A, p, n, q, j, x, k, E, t, C, o, d, i, e, a, b, y, s, r, B, g, v, l
	o = 179
	while true do
		if o <= 0 then
			E = up[11].value
			o = ((E and (o + 25)) or (87))
		elseif o >= 1 and o <= 2 then
			o = (40 / o)
			E(t, r)
		elseif o == 3 then
			j = j(E)
			E = up[15].value
			o = ((E and 43) or (239))
		elseif o == 4 then
			B(_, p)
			o = (((a >= f) and (34)) or (115))
		elseif o == 5 then
			o, E = 181, up[12].value
		elseif o == 6 then
			o, r = (1512 / o), r(y)
			t = (not r)
		elseif o == 7 then
			o, q = (o + 29), Vector3
			_, B, q, g = A.Z, 0, A.X, q.new
		elseif o >= 8 and o <= 11 then
			o = ((s and (737 / o)) or (224))
		elseif o == 12 then
			y, o, up[3].value = tick, (84 - o), t
		elseif o >= 13 and o <= 14 then
			return
		elseif o >= 15 and o <= 18 then
			C, D, x, o, d = up[6].value, 99, r, (o + 21), t
		elseif o == 19 then
			E = nil
			up[3].value, E = E, false
			up[30].value = E
			return
		elseif o >= 20 and o <= 21 then
			B = true
			o, y.Jump = 198, B
		elseif o >= 22 and o <= 26 then
			o, E = 74, up[17].value
		elseif o >= 27 and o <= 30 then
			C = C()
			up[3].value = C
			return
		elseif o == 31 then
			o, t = (94 - o), false
			t, up[30].value = up[8].value, t
		elseif o == 32 then
			r = r(y, s)
			y = t
			o = ((y and (155)) or (158))
		elseif o == 33 then
			x = x(g, q)
			_, o, B, g = up[26].value, 78, x, t.CFrame
			g, q = g.Lerp, g
		elseif o == 34 then
			return
		elseif o >= 35 and o <= 36 then
			g = g(q, B, _)
			x = g.Unit
			d, g = (-x), CFrame
			g, x, o, q = t.Position, g.new, (o + (-3)), t.Position
			q = (q + d)
		elseif o == 37 then
			C = C(d, x)
			o, x = (1049 - o), r.Position
			q, d, B, g, x = C, (C - x), y, r, up[16].value
		elseif o == 38 then
			g = g(q, B, _)
			_, e = t.Position, 3
			p = (d * e)
			o, B, l = (129 - o), (_ + p), math
			l, e = tick, l.sin
		elseif o == 40 then
			up[18].value, t = j, up[15].value
			E = (not t)
			o = ((E and (19)) or (106))
		elseif o == 41 then
			o, r = (155 - o), up[3].value
			t = (not r)
		elseif o == 42 then
			r = up[3].value
			t = (not r)
			o = ((t and (190 - o)) or (133))
		elseif o == 43 then
			E = j
			o = (((D > m) and 140) or 239)
		elseif o == 46 then
			r = up[3].value
			o, t = (96 - o), (E ~= r)
		elseif o >= 47 and o <= 49 then
			o, B, g = (o + 914), up[3].value, up[4].value
			q, B = B.Character, x
		elseif o == 50 then
			o = ((t and (92 - o)) or (274 - o))
		elseif o == 51 then
			s = y.Character
			o = (((D <= m) and (93 - o)) or (o + 152))
		elseif o >= 52 and o <= 53 then
			o, s = (223 - o), y
		elseif o >= 54 and o <= 60 then
			o, p, _, B = 389, x, y, y.MoveTo
		elseif o == 61 then
			r = r(y, s)
			s, o, A, y = i, 188, "Humanoid", i.FindFirstChild
		elseif o == 62 then
			C, A = r.Position, t.Position
			s = (A - C)
			A, C = s.Magnitude, 50
			o = (((A > C) and (302 - o)) or (o + (-46)))
		elseif o == 63 then
			t = t()
			up[3].value = t
			t = up[3].value
			o = ((t and (235 - o)) or (212 - o))
		elseif o == 64 then
			o, t = (318 - o), tick
		elseif o >= 65 and o <= 67 then
			d, C = t.Position, r.Position
			A = (C - d)
			s, x, d = A.Magnitude, t.Position, y.Position
			C = (d - x)
			A, d = C.Magnitude, 4
			C = (s - d)
			o = (((A < C) and (o + 104)) or (o + 157))
		elseif o == 68 then
			y, o, A = E.Character, 144, "HumanoidRootPart"
			y, s = y.FindFirstChild, y
		elseif o == 69 then
			return
		elseif o >= 70 and o <= 71 then
			E = E()
			o = ((E and (5530 / o)) or (o + (-30)))
		elseif o == 72 then
			y = y()
			s = up[2].value
			r = (y + s)
			up[25].value = r
			o = (((D <= m) and (14472 / o)) or (186))
		elseif o >= 73 and o <= 77 then
			E = E()
			t = E
			o = ((t and (168 - o)) or (195))
		elseif o == 78 then
			g = g(q, B, _)
			t.CFrame = g
			q = Vector3
			B, g = d.Z, q.new
			_, o, B, q = d.X, 38, 0, (-B)
		elseif o >= 79 and o <= 80 then
			o, up[3].value = (3160 / o), E
		elseif o == 81 then
			f, g, D = 3, 8, 242
			o = (((A < g) and (147)) or 143)
		elseif o == 83 then
			g = x
			o = (((m >= a) and (189)) or (179))
		elseif o == 84 then
			o = ((s and (53)) or (170))
		elseif o >= 85 and o <= 86 then
			E = up[14].value
			o = ((E and (14)) or (o + 101))
		elseif o >= 87 and o <= 90 then
			o, D, m, E = (20358 / o), 39, 91, up[8].value
		elseif o == 91 then
			l = l()
			o, k = (17927 / o), up[20].value
			l = (l * k)
		elseif o == 92 then
			v, m, D, b = 118, 24, 129, 206
			o = ((t and (164)) or (69))
		elseif o == 93 then
			m, D = 164, 167
			o = ((s and (o + 125)) or (11))
		elseif o == 94 then
			r = up[21].value
			t = (E > r)
			o = (((D < m) and (216)) or (289 - o))
		elseif o >= 95 and o <= 97 then
			t = t()
			o = ((t and (1164 / o)) or (225 - o))
		elseif o == 98 then
			t = nil
			up[3].value = t
			return
		elseif o == 99 then
			m, D = 70, 243
			o = ((t and (226)) or (9108 / o))
		elseif o == 100 then
			C, d = s.Position, t.Position
			A = (C - d)
			C, d = A.Magnitude, up[13].value
			o = (((C <= d) and (107 - o)) or (3400 / o))
		elseif o == 101 then
			t = t(r)
			E = (not t)
			o = ((E and (505 / o)) or (0))
		elseif o == 106 then
			E = (not j)
			o = ((E and (177)) or (86))
		elseif o == 110 then
			t = t(r, y)
			y = up[3].value
			r = y.Character
			o = ((r and (111)) or (173))
		elseif o >= 111 and o <= 112 then
			y = up[3].value
			o, r, s = (237 - o), y.Character, "HumanoidRootPart"
			r, y = r.FindFirstChild, r
		elseif o == 113 then
			r = r()
			y = up[2].value
			o, t = 149, (r + y)
			up[25].value = t
		elseif o == 114 then
			o = ((t and (252)) or (o + 135))
		elseif o == 115 then
			o, t = (o + (-16)), i
		elseif o >= 116 and o <= 117 then
			s, C = y.Character, "HumanoidRootPart"
			o, A, s = 207, s, s.FindFirstChild
		elseif o == 118 then
			D, m, n, u = 142, 120, 22, 113
			o = ((E and (160)) or 40)
		elseif o >= 119 and o <= 121 then
			o, E = 1, true
			up[14].value, t = E, task
			E, r, t = t.delay, fn_nf({h[14], h[15], h[25], h[29], h[2], h[3], h[8], h[28]}), up[10].value
		elseif o >= 122 and o <= 124 then
			r = r()
			y = up[2].value
			t = (r + y)
			up[25].value = t
			o = (((D < m) and (224)) or (116))
		elseif o == 125 then
			q, p, o, _ = r.Position, 0.1, (120625 / o), d.Unit
			B = (_ * p)
			g, q, x = y, (q + B), y.MoveTo
		elseif o >= 126 and o <= 127 then
			o, r = 173, r(y, s)
		elseif o >= 128 and o <= 129 then
			r = nil
			up[3].value = r
			o = (((a < f) and (201)) or (100))
		elseif o == 130 then
			r = r()
			y = up[25].value
			t = (r >= y)
			o = ((t and (14820 / o)) or (5330 / o))
		elseif o >= 131 and o <= 133 then
			m, r, t, o, D, y = 153, i, i.FindFirstChild, 110, 140, "HumanoidRootPart"
		elseif o >= 134 and o <= 137 then
			s = r
			o = (((D < m) and (o + 115)) or (221 - o))
		elseif o == 138 then
			t = up[3].value
			o = ((t and (253 - o)) or (99))
		elseif o == 140 then
			g, p = g.Unit, math
			_, o, p = p.sin, 983, tick
		elseif o == 142 then
			t = up[18].value
			E = (not t)
			o = (((D <= m) and 118) or 106)
		elseif o == 143 then
			B, o, _, p, g, q = x, 576, i, r, up[9].value, r.Position
		elseif o == 144 then
			y = y(s, A)
			o = (((D < m) and (246)) or (o + 3))
		elseif o >= 145 and o <= 147 then
			o, g = (40866 / o), nil
			g, B, q, up[1].value = y.MoveTo, x, y, g
		elseif o == 148 then
			r, o, up[3].value = tick, (18204 / o), E
		elseif o == 149 then
			return
		elseif o >= 150 and o <= 153 then
			y = y()
			s = y
			o = ((s and (203 - o)) or (203))
		elseif o == 154 then
			o = ((g and (190)) or (o + (-73)))
		elseif o >= 155 and o <= 157 then
			o, y = 158, r
		elseif o >= 158 and o <= 159 then
			m, D = 66, 212
			o = ((y and (220)) or (192 - o))
		elseif o == 160 then
			E = nil
			E, up[3].value = nil, E
			E, up[23].value = false, E
			up[7].value, up[30].value, t = E, E, {}
			E = t
			t, up[22].value, E = 0, E, up[10].value
			o = (((E > t) and (o + (-39))) or (224 - o))
		elseif o >= 161 and o <= 164 then
			r, a, f = up[3].value, 144, 28
			o, t, y = 215, r.Character, "HumanoidRootPart"
			r, t = t, t.FindFirstChild
		elseif o == 165 then
			o, t = 200, tick
		elseif o >= 166 and o <= 169 then
			d = d()
			x = up[2].value
			C = (d + x)
			o, up[25].value = (37408 / o), C
		elseif o == 170 then
			o = ((s and (232 - o)) or (o + (-101)))
		elseif o == 171 then
			up[3].value, o, d = E, (28557 / o), tick
		elseif o == 172 then
			o, r = (19436 / o), tick
		elseif o == 173 then
			y = E.Character
			o = ((y and (o + (-105))) or (o + 73))
		elseif o >= 174 and o <= 177 then
			return
		elseif o == 179 then
			j, D, m = up[28].value, 73, 162
			i, j = j.Character, up[29].value
			o, E = 3, i
		elseif o == 181 then
			E()
			return
		elseif o >= 182 and o <= 186 then
			o, B = (151032 / o), Vector3
			B, _, q = 1, 0, B.new
			p = _
		elseif o == 187 then
			f, a, t, o, r = 173, 189, up[19].value, 101, up[28].value
		elseif o == 188 then
			y = y(s, A)
			s = t
			o = ((s and (25756 / o)) or (272 - o))
		elseif o == 189 then
			B = r.Position
			q, _ = (g - B), Vector3
			_, p, B, o, e = q.X, 0, _.new, 484, q.Z
		elseif o == 190 then
			o, q = (o + 85), Vector3
			g, B = q.new, d.Z
			q, B, _ = (-B), 0, d.X
		elseif o >= 191 and o <= 195 then
			o = ((t and (216)) or (o + (-108)))
		elseif o >= 196 and o <= 197 then
			o, e = 4, e(l)
			e, p = up[5].value, (g * e)
			_ = (p * e)
			q = (B + _)
			p, _, B = q, r, r.MoveTo
		elseif o == 198 then
			q, x, o, g = "Tool", i.FindFirstChildOfClass, (o + 243), i
		elseif o >= 199 and o <= 200 then
			t = t()
			s, y = 1, up[25].value
			r = (y + s)
			o = (((t > r) and (6200 / o)) or (149))
		elseif o == 201 then
			t = up[7].value
			o = ((t and (19698 / o)) or (o + (-63)))
		elseif o >= 202 and o <= 205 then
			o = ((s and (o + (-87))) or (o + (-169)))
		elseif o == 206 then
			o, r = (336 - o), tick
		elseif o >= 207 and o <= 213 then
			s = s(A, C)
			o = ((s and (20700 / o)) or (34))
		elseif o == 214 then
			t, o, a, f = up[8].value, 97, 11, 232
		elseif o == 215 then
			t = t(r, y)
			y, r, o, s = i, i.FindFirstChild, (276 - o), "HumanoidRootPart"
		elseif o == 216 then
			t, y, o, r = i.FindFirstChild, "HumanoidRootPart", 247, i
		elseif o == 217 then
			p, _, o, B = g, y, (116312 / o), y.MoveTo
		elseif o == 218 then
			s = y
			o = (((D <= m) and (5450 / o)) or (11))
		elseif o >= 219 and o <= 220 then
			o, y = 152, up[8].value
		elseif o >= 221 and o <= 224 then
			t = up[30].value
			o = ((t and (165)) or (206))
		elseif o == 225 then
			B, q, a, m = up[31].value, d.Unit, 165, 177
			g = (q * B)
			q, x = up[24].value, (C - g)
			g = (A <= q)
			o = ((g and (232)) or (34650 / o))
		elseif o >= 226 and o <= 231 then
			r = up[3].value
			t = r.Character
			o = (((D < m) and (186)) or (92))
		elseif o == 232 then
			q = 3
			g = (A > q)
			o = (((f <= q) and (11600 / o)) or (154))
		elseif o >= 233 and o <= 234 then
			E = E()
			t = E
			o = ((t and (46)) or (11700 / o))
		elseif o == 239 then
			D, m = 117, 156
			o = ((E and 142) or (118))
		elseif o >= 240 and o <= 243 then
			o, C = (267 - o), up[8].value
		elseif o == 244 then
			o, s = (o + (-151)), r
		elseif o >= 245 and o <= 246 then
			s = t
			o = ((s and (60024 / o)) or (339 - o))
		elseif o >= 247 and o <= 248 then
			o, t = (279 - o), t(r, y)
			s, y, r = "Humanoid", i, i.FindFirstChild
		elseif o == 249 then
			o, r, y = (o + (-243)), up[19].value, up[3].value
		elseif o >= 250 and o <= 252 then
			D, m = 188, 237
			o = ((t and (214)) or (453 - o))
		elseif o >= 253 and o <= 274 then
			t = t()
			o, r = (o + (-184)), up[2].value
			E = (t + r)
			up[25].value, E = E, up[8].value
		elseif o >= 275 and o <= 277 then
			g = g(q, B, _)
			B, q = 0, g.Magnitude
			o = (((q == B) and (461 - o)) or (140))
		elseif o == 278 then
			g(q, B)
			o = (((u <= n) and (87)) or (55044 / o))
		elseif o >= 279 and o <= 389 then
			B(_, p)
			o = (((D > f) and (o + (-191))) or (216))
		elseif o >= 390 and o <= 441 then
			x = x(g, q)
			o = ((x and (48)) or (69))
		elseif o == 484 then
			B = B(_, p, e)
			q = B
			_, B = 0.5, q.Magnitude
			o = (((B > _) and (217)) or (60))
		elseif o >= 485 and o <= 536 then
			B(_, p)
			B, p, _, l = up[27].value, r, i, Vector3
			l, e, k = 0, l.new, (-1)
			o, w = (505984 / o), l
		elseif o >= 537 and o <= 550 then
			B = B(_, p, e, l)
			o = ((B and (21)) or (o + (-352)))
		elseif o == 576 then
			g(q, B, _, p)
			g = up[1].value
			o = ((g and 189) or (83))
		elseif o >= 577 and o <= 943 then
			q = q(B, _, p)
			g = q
			o = (((D <= B) and (50)) or (o + (-672)))
		elseif o >= 944 and o <= 949 then
			o, e = (o + (-394)), e(l, k, w)
			l = 3
		elseif o == 950 then
			_ = _(p)
			p = up[5].value
			B = (_ * p)
			q = (g * B)
			x = (x + q)
			o = (((b < v) and 106) or 81)
		elseif o >= 951 and o <= 962 then
			o = 69
			g(q, B)
		elseif o >= 963 and o <= 982 then
			x(g, q)
			o = (((a >= p) and (191070 / o)) or (31))
		elseif o == 983 then
			p = p()
			e = up[20].value
			o, p = 950, (p * e)
		elseif o >= 984 then
			x(g, q, B)
			x = up[31].value
			o = (((A > x) and (227700 / o)) or (125))
		else
			break
		end
	end
	end
end

fn__c = function()
	return function()
	return
	end
end

fn_H = function(up)
	return function(e)
	local b, d, _, c
	_ = 124
	while true do
		if _ == 124 then
			e = {value = e}
			_, e[2] = 156, e
			d, b = fn_be({a[1], e}), e.value.CharacterAdded
			b, c = b.Connect, b
		elseif _ == 156 then
			b(c, d)
			return
		else
			break
		end
	end
	end
end

fn_ga = function(up)
	return function(i)
	local j, l, n, a, d, e, m, c, _, k
	_ = 155
	while true do
		if _ <= 32 then
			_ = ((n and (196)) or (756 / _))
		elseif _ == 33 then
			m, k, d = 125, 5, 57
			_ = ((n and (122 - _)) or (127))
		elseif _ >= 34 and _ <= 42 then
			n = "Enemy detection disabled"
			_ = (((k >= d) and (_ + 154)) or (233 - _))
		elseif _ >= 43 and _ <= 69 then
			_ = (154 - _)
			j(c, l)
		elseif _ == 70 then
			j()
			e, l, j = _G, {}, up[4].value
			a, e = e.SelectedLanguage, "Arabic"
			n = (a == e)
			_ = ((n and (191)) or (33))
		elseif _ >= 71 and _ <= 76 then
			_, n = 18, "تم إيقاف كشف الأعداء"
		elseif _ >= 77 and _ <= 81 then
			j = false
			j, up[3].value = nil, j
			l, up[5].value, e, j = {}, j, _G, up[4].value
			a, e = e.SelectedLanguage, "Arabic"
			n = (a == e)
			_ = ((n and (_ + (-5))) or (99 - _))
		elseif _ >= 82 and _ <= 88 then
			j(c, l)
			_ = (((k <= n) and (233)) or (186 - _))
		elseif _ == 89 then
			_, l.Title = 84, n
			n = ""
			l.Content = n
			n = 3
			l.Duration = n
			c, j = j, j.Notify
		elseif _ >= 90 and _ <= 126 then
			return
		elseif _ >= 127 and _ <= 154 then
			n = "Enemy detection enabled"
			_ = (((d <= m) and (89)) or (155))
		elseif _ == 155 then
			k, d, up[1].value = 168, 109, i
			_ = ((i and (158)) or (195))
		elseif _ >= 156 and _ <= 158 then
			j, _, d, k = up[2].value, (11060 / _), 102, 121
		elseif _ >= 159 and _ <= 191 then
			n = "تم تفعيل كشف الأعداء"
			_ = (((k <= d) and (127)) or (33))
		elseif _ >= 192 and _ <= 195 then
			j = up[6].value
			_ = ((j and (233)) or (81))
		elseif _ == 196 then
			l.Title = n
			n = ""
			l.Content = n
			n = 3
			l.Duration = n
			c, _, j = j, 52, j.Notify
		elseif _ >= 197 then
			_, j = (18873 / _), nil
			up[6].value = j
		else
			break
		end
	end
	end
end

fn_md = function(up)
	return function(e)
	local d, c, b, _
	_ = 81
	while true do
		if _ == 81 then
			b, _, d, c = up[1].value, 242, up[2].value, e
		elseif _ == 242 then
			b(c, d)
			return
		else
			break
		end
	end
	end
end

fn_Id = function(up)
	return function()
	local _, b, e
	_ = 203
	while true do
		if _ == 34 then
			e(b)
			return
		elseif _ == 203 then
			e = nil
			up[1].value, _, b = e, 34, task
			e, b = b.spawn, fn_zf({a[2], a[4], a[5], a[3]})
		else
			break
		end
	end
	end
end

fn_Mc = function()
	return function()
	return
	end
end

fn_Ha = function(up)
	return function()
	local g, b, j, k, c, a, i, l, _
	_ = 127
	while true do
		if _ <= 5 then
			_ = 59
			c(l)
		elseif _ >= 6 and _ <= 38 then
			_, c = 226, up[4].value
			c, l = c.Stop, c
		elseif _ >= 39 and _ <= 59 then
			l = Instance
			c, _, l = l.new, 134, "Animation"
		elseif _ >= 60 and _ <= 69 then
			k, b = 86, 58
			_ = ((c and (38)) or (157))
		elseif _ >= 70 and _ <= 77 then
			_, j = 223, up[1].value
			i = j.CharacterAdded
			i, j = i.Wait, i
		elseif _ >= 78 and _ <= 98 then
			c, _, j, l = i, 210, i.WaitForChild, "Humanoid"
		elseif _ == 99 then
			l = l(g, a)
			up[4].value = l
			_, l = (299 - _), up[4].value
			l, g = l.Play, l
		elseif _ >= 100 and _ <= 105 then
			return
		elseif _ >= 106 and _ <= 116 then
			_, c = 69, up[4].value
		elseif _ == 127 then
			j = up[1].value
			i = j.Character
			_ = ((i and (97)) or (77))
		elseif _ >= 128 and _ <= 156 then
			c = c(l)
			g, a = "rbxassetid://", up[3].value
			l = (g .. a)
			c.AnimationId = l
			l, g, _, a = j.LoadAnimation, j, (233 - _), c
		elseif _ == 157 then
			c = up[4].value
			_ = ((c and (196)) or (59))
		elseif _ >= 158 and _ <= 196 then
			_, c = 5, up[4].value
			c, l = c.Stop, c
		elseif _ >= 197 and _ <= 200 then
			l(g)
			l = true
			up[2].value = l
			_ = (((b < k) and (_ + (-95))) or (259 - _))
		elseif _ >= 201 and _ <= 210 then
			j = j(c, l)
			c = up[2].value
			_ = ((c and (24360 / _)) or (14490 / _))
		elseif _ >= 211 and _ <= 223 then
			_, i = 97, i(j)
		elseif _ >= 224 then
			c(l)
			_, c = 105, false
			up[2].value = c
		else
			break
		end
	end
	end
end

fn_Gc = function(up)
	return function()
	local c, a, e, j, _, i, b, d, g
	_ = 21
	while true do
		if _ <= 7 then
			j = j(c, d, g, a)
			i.Position = j
			c = Color3
			j, _, c, d = c.fromRGB, (_ + 118), 255, 0
			g = d
		elseif _ == 8 then
			j = j(c, d, g)
			i.TextColor3 = j
			d = Enum
			c = d.Font
			_, j = (1152 / _), c.SourceSansBold
			i.Font = j
			j = true
			i.TextScaled = j
			j = up[1].value
			i.Parent = j
			j = Instance
			i, j = j.new, "UICorner"
		elseif _ == 21 then
			i = up[1].value
			_ = ((i and (23)) or (243))
		elseif _ == 23 then
			i = up[1].value
			i, _, j = i.Destroy, (226 - _), i
		elseif _ >= 24 and _ <= 35 then
			j = j(c, d, g, a)
			i.Size = j
			c = UDim2
			_, c, d, j, g = 7, 0.5, (-30), c.new, 0.8
			a = d
		elseif _ >= 36 and _ <= 80 then
			_, i = 35, i(j)
			up[4].value = i
			c, i = UDim2, up[4].value
			d, c, j = 60, 0, c.new
			a, g = d, c
		elseif _ >= 81 and _ <= 116 then
			a(e, b)
			_, e = 175, up[4].value
			b, a = up[3].value, e.MouseButton1Click
			e, a = a, a.Connect
		elseif _ == 117 then
			_, j = (_ + 104), j(c, d)
			i.CornerRadius = j
			j = up[4].value
			i.Parent = j
			c = Instance
			j, c = c.new, "UIStroke"
		elseif _ >= 118 and _ <= 125 then
			j = j(c, d, g)
			i.BackgroundColor3 = j
			j = "Dance"
			i.Text = j
			_, c = (_ + (-117)), Color3
			c, j = 255, c.fromRGB
			d, g = c, c
		elseif _ >= 126 and _ <= 140 then
			i = i(j)
			_, up[1].value = 80, i
			j, i = "PhantomXPro_Dance", up[1].value
			i.Name = j
			c = game
			j = c.CoreGui
			i.Parent = j
			j = false
			i.ResetOnSpawn = j
			j = up[2].value
			i.Enabled = j
			j = Instance
			j, i = "TextButton", j.new
		elseif _ >= 141 and _ <= 144 then
			i = i(j)
			c = UDim
			d, _, j, c = 0, (261 - _), c.new, 1
		elseif _ >= 145 and _ <= 146 then
			_ = (12410 / _)
			a(e, b)
			e = up[4].value
			a, b = e.InputEnded, fn_gf({c})
			a, e = a.Connect, a
		elseif _ >= 147 and _ <= 175 then
			a(e, b)
			return
		elseif _ >= 176 and _ <= 203 then
			_ = (49329 / _)
			i(j)
		elseif _ >= 204 and _ <= 221 then
			j = j(c)
			c = 3
			_, j.Thickness = 242, c
			d = Color3
			d, g, c = 150, 0, d.fromRGB
			a = g
		elseif _ >= 222 and _ <= 229 then
			a(e, b)
			e = up[4].value
			b, a = fn_ff({c, d, g, h[4]}), e.InputChanged
			_, a, e = 146, a.Connect, a
		elseif _ >= 230 and _ <= 242 then
			c = c(d, g, a)
			_, j.Color = 229, c
			c = up[4].value
			j.Parent = c
			c = false
			c = {value = c}
			d, g = nil, nil
			d = {value = d}
			g = {value = g}
			e = up[4].value
			b, a = fn_hf({c, d, h[4], g}), e.InputBegan
			a, e = a.Connect, a
		elseif _ >= 243 then
			j = Instance
			_, j, i = 140, "ScreenGui", j.new
		else
			break
		end
	end
	end
end

fn_Vc = function(up)
	return function()
	local e, d, c, b, g, _
	_ = 172
	while true do
		if _ == 41 then
			e(b)
			g, e, d, _, c = "linkCopied", up[1].value, up[2].value, 181, {}
		elseif _ == 158 then
			d = d(g)
			c.Content = d
			d = 4
			_, c.Duration = 191, d
			e, b = e.Notify, e
		elseif _ == 172 then
			e, _, b = setclipboard, 41, "https://discord.gg/uRtbxxxrau"
		elseif _ == 181 then
			_, d = 158, d(g)
			c.Title = d
			d, g = up[2].value, "linkCopiedContent"
		elseif _ == 191 then
			e(b, c)
			return
		else
			break
		end
	end
	end
end

fn_db = function()
	return function(e)
	local _, b, g, d, c
	_ = 209
	while true do
		if _ <= 137 then
			b = pack(b(c, d, g))
			return unpack(b)
		elseif _ >= 138 and _ <= 208 then
			_, c = 137, Color3
			b, d, c, g = c.fromRGB, 185, 235, 145
		elseif _ == 209 then
			b = (not e)
			_ = ((b and (141)) or (240))
		elseif _ >= 210 then
			b = e.Color
			return b
		else
			break
		end
	end
	end
end

fn_Ib = function(up)
	return function(e)
	local d, c, b, _
	_ = 12
	while true do
		if _ == 12 then
			d = up[1].value
			c = d.ANC
			b = (not c)
			_ = ((b and (165)) or (117))
		elseif _ >= 13 and _ <= 31 then
			_, c = (_ + 48), Instance
			c, b = "NoCollisionConstraint", c.new
		elseif _ >= 32 and _ <= 47 then
			return
		elseif _ >= 48 and _ <= 79 then
			b = b(c)
			c = "NoCollisionConstraint"
			b.Name = c
			b.Parent = e
			return
		elseif _ >= 80 and _ <= 117 then
			d, _, b, c = "NoCollisionConstraint", (_ + 123), e.FindFirstChild, e
		elseif _ >= 118 and _ <= 165 then
			return
		elseif _ >= 166 then
			b = b(c, d)
			_ = ((b and (47)) or (271 - _))
		else
			break
		end
	end
	end
end

fn_Nc = function()
	return function(i, b)
	local _, g, c, d
	_ = 53
	while true do
		if _ == 35 then
			d = Instance
			c, _, d = d.new, 61, "Weld"
		elseif _ == 53 then
			c, d, _, g = b.FindFirstChild, b, 127, "Weld"
		elseif _ == 61 then
			_, c = 150, c(d)
			d = "Weld"
			c.Name = d
			c.Part0 = i
			c.Part1 = b
			g = CFrame
			d = g.new
		elseif _ == 84 then
			d = d()
			c.C1 = d
			c.Parent = b
			return c
		elseif _ == 127 then
			c = c(d, g)
			_ = ((c and 132) or 35)
		elseif _ == 132 then
			return
		elseif _ == 150 then
			_, d = 84, d()
			c.C0 = d
			d = g.new
		else
			break
		end
	end
	end
end

fn_Tc = function(up)
	return function(i, j)
	local r, c, l, s, a, p, m, _, g, b, d, q, o, k
	o = 54
	while true do
		if o <= 1 then
			g = g()
			m.C0 = g
			o, g = (131 / o), q.new
		elseif o >= 2 and o <= 16 then
			b = b(k, d)
			o = ((b and (247)) or (525 / o))
		elseif o == 17 then
			k = k(d, m)
			o = (((_ > p) and (194 - o)) or (192 - o))
		elseif o >= 18 and o <= 22 then
			o = ((m and (92 - o)) or (3850 / o))
		elseif o == 31 then
			return
		elseif o == 54 then
			c, o, l, r = ipairs, 238, i.GetChildren, i
		elseif o == 62 then
			k, o, d, b = s, (186 / o), "Accessory", s.IsA
		elseif o >= 63 and o <= 69 then
			k = k(d)
			k.Parent = j
			d, g, o, m = k.FindFirstChild, "Handle", 148, k
		elseif o == 70 then
			g = up[1].value
			m = g.VTr
			d.Transparency = m
			m = false
			d.CanCollide = m
			m = true
			d.Massless = m
			o, g = 159, Instance
			g, m = "Weld", g.new
		elseif o >= 71 and o <= 72 then
			b = b(k, d)
			k = b
			o = ((k and (156)) or (o + 105))
		elseif o == 85 then
			c, l, r = c(unpack(l))
			c, l, r = iter(c, l, r)
			a, s = c(l, r)
			r = a
			o = (((r == nil) and 31) or (62))
		elseif o >= 86 and o <= 131 then
			g = g()
			m.C1 = g
			o, m.Parent = 175, d
		elseif o >= 132 and o <= 148 then
			d = d(m, g)
			m = d
			o = ((m and (22496 / o)) or (22))
		elseif o >= 149 and o <= 152 then
			g, q, o, m = d, "BasePart", (24320 / o), d.IsA
		elseif o >= 153 and o <= 158 then
			m, d, o, k = "BasePart", b, (2652 / o), b.IsA
		elseif o == 159 then
			m = m(g)
			g = "AccessoryWeld"
			m.Name = g
			o, m.Part0 = 1, j
			m.Part1 = d
			q = CFrame
			g = q.new
		elseif o == 160 then
			o, m = 22, m(g, q)
		elseif o >= 161 and o <= 175 then
			a, s = c(l, r)
			r = a
			o = (((r == nil) and (31)) or (237 - o))
		elseif o >= 176 and o <= 177 then
			o = ((k and (235)) or (175))
		elseif o >= 178 and o <= 237 then
			d, o, k = s, 68, s.Clone
		elseif o == 238 then
			o, l = 85, pack(l(r))
		elseif o >= 239 then
			d, _, p, o, b, k = "Handle", 200, 100, (17784 / o), s.FindFirstChild, s
		else
			break
		end
	end
	end
end

fn_xb = function()
	return function(i, j)
	local c, g, a, d, _, e
	_ = 214
	while true do
		if _ == 88 then
			d(unpack(g))
			e, a, _, g, d = "ShirtGraphic", i, 227, i.FindFirstChild, c
		elseif _ == 142 then
			d(unpack(g))
			return
		elseif _ == 158 then
			d(unpack(g))
			e, g, d, _, a = "Pants", i.FindFirstChild, c, 163, i
		elseif _ == 163 then
			_, g = 88, pack(g(a, e))
		elseif _ == 214 then
			j = {value = j}
			_, c = 228, fn_Ae({j})
			a, e, d, g = i, "Shirt", c, i.FindFirstChild
		elseif _ == 227 then
			_, g = 142, pack(g(a, e))
		elseif _ == 228 then
			_, g = 158, pack(g(a, e))
		else
			break
		end
	end
	end
end

fn__a = function(up)
	return function(i, j, c, l)
	local k, o, d, g, a, e, p, _, b, m
	o = 73
	while true do
		if o <= 17 then
			k = Enum
			b = k.SurfaceType
			o, e = 244, b.Inlet
		elseif o == 18 then
			a = a(e, b)
			o = ((a and (2232 / o)) or (224))
		elseif o >= 19 and o <= 21 then
			e = e(b)
			a.Color = e
			e = i.Material
			o = ((e and (186 - o)) or (77 - o))
		elseif o == 22 then
			o, b = 215, Instance
			b, e = "SpecialMesh", b.new
		elseif o == 23 then
			b, k, o, e = c, a, (71 - o), up[3].value
		elseif o == 24 then
			b = b(k, d, m)
			o, e.Scale = 88, b
			e.Parent = a
			b, k, d = up[5].value, c, a
		elseif o == 25 then
			b, e, o, k = j, j.find, 60, "Leg"
		elseif o >= 26 and o <= 57 then
			o = (6000 / o)
			e(b, k)
		elseif o == 58 then
			k = Enum
			o, b = 167, k.Material
			e = b.Plastic
		elseif o >= 59 and o <= 60 then
			o, e = 127, e(b, k)
		elseif o >= 61 and o <= 64 then
			k = Enum
			b = k.SurfaceType
			e = b.Studs
			a.TopSurface = e
			o = (((g >= _) and (80)) or (179))
		elseif o >= 65 and o <= 66 then
			a.Parent = l
			o, k, b, e = (218 - o), a, i, up[6].value
		elseif o >= 67 and o <= 68 then
			b = b(k, d, m)
			e.Color3 = b
			b = 1
			e.ZIndex = b
			e.Parent = a
			o = (((g > k) and (98)) or (o + 176))
		elseif o == 73 then
			o, a = 137, "_Visual"
			p = (j .. a)
			e, b, a = l, p, l.FindFirstChild
		elseif o >= 80 and o <= 83 then
			b, g, _ = "Head", 118, 46
			e = (j == b)
			o = ((e and (5)) or (o + 164))
		elseif o == 84 then
			o = ((e and (127)) or (o + (-59)))
		elseif o >= 85 and o <= 87 then
			e = "Torso"
			o = (((j == e) and (179)) or (8330 / o))
		elseif o == 88 then
			o = (o + (-3))
			b(k, d)
		elseif o >= 89 and o <= 104 then
			return a
		elseif o == 105 then
			e = i.Size
			o = (((g < _) and (23100 / o)) or (288 - o))
		elseif o >= 106 and o <= 115 then
			g, a, _ = 227, "Head", 11
			o = (((j == a) and (198)) or (o + 109))
		elseif o >= 116 and o <= 124 then
			o, b, e = (31620 / o), a, a.Destroy
		elseif o == 125 then
			e, g = "Head", 32
			o = (((j == e) and (2750 / o)) or (10625 / o))
		elseif o >= 126 and o <= 127 then
			_, g = 22, 154
			o = ((e and (64)) or (o + 3))
		elseif o >= 128 and o <= 133 then
			k = Enum
			b = k.SurfaceType
			o, e = 80, b.Smooth
			a.TopSurface = e
		elseif o >= 134 and o <= 136 then
			k = Enum
			b = k.SurfaceType
			e = b.Weld
			a.LeftSurface = e
			b = k.SurfaceType
			e = b.Weld
			a.RightSurface = e
			o = (((g >= _) and (o + (-68))) or (22))
		elseif o == 137 then
			a = a(e, b)
			o = ((a and 183) or (115))
		elseif o >= 138 and o <= 145 then
			k = Enum
			b = k.SurfaceType
			e = b.Smooth
			o = (((g >= _) and (o + 35)) or (290 - o))
		elseif o >= 146 and o <= 152 then
			e(b, k)
			e = "Torso"
			o = (((j == e) and (o + (-129))) or (277 - o))
		elseif o >= 153 and o <= 161 then
			e = e()
			a.PivotOffset = e
			b = "Head"
			e = (j == b)
			o = ((e and (84)) or (34632 / o))
		elseif o == 162 then
			o, k = 66, Enum
			b = k.SurfaceType
			e = b.Smooth
			a.LeftSurface = e
			b = k.SurfaceType
			e = b.Smooth
			a.RightSurface = e
		elseif o >= 163 and o <= 167 then
			a.Material = e
			b = up[4].value
			e = b.VTr
			o, a.Transparency = (o + (-11)), e
			e = false
			a.CanCollide = e
			e = true
			a.CanTouch = e
			a.CanQuery = e
			a.Massless = e
			a.Locked = e
			e = false
			a.Anchored = e
			e = true
			a.CastShadow = e
			e = b.CG
			a.CollisionGroup = e
			b = CFrame
			e = b.new
		elseif o >= 168 and o <= 179 then
			o, b = (33473 / o), Instance
			b, e = "Decal", b.new
		elseif o == 180 then
			a.BottomSurface, _, g = e, 24, 83
			k = Enum
			b = k.SurfaceType
			e = b.Smooth
			a.FrontSurface = e
			b = k.SurfaceType
			e = b.Smooth
			a.BackSurface = e
			e = "Torso"
			o = (((j == e) and (314 - o)) or (342 - o))
		elseif o == 183 then
			return
		elseif o >= 184 and o <= 191 then
			e = e(b)
			b = "roblox"
			e.Name = b
			b = ""
			e.Texture = b
			d = Enum
			k = d.NormalId
			b = k.Front
			e.Face = b
			o, b = 68, 0
			e.Transparency = b
			k = Color3
			b, k = k.new, 1
			d, m = k, k
		elseif o >= 192 and o <= 197 then
			o, e = 84, e(b, k)
		elseif o == 198 then
			e, o, a, b = i, (216 - o), i.FindFirstChild, "face"
		elseif o >= 199 and o <= 219 then
			e = e(b)
			d = Enum
			k = d.MeshType
			b = k.Head
			e.MeshType = b
			k = Vector3
			b, o, k = k.new, (o + (-191)), 1.25
			d = k
			m = d
		elseif o >= 220 and o <= 221 then
			a.Size = e
			e = i.CFrame
			o, a.CFrame = (239 - o), e
			b, e = i, up[2].value
		elseif o == 222 then
			o, b, e, k = 192, j, j.find, "Arm"
		elseif o >= 223 and o <= 224 then
			g, e, o, _ = 168, Instance, 225, 210
			a, e = e.new, "Part"
		elseif o >= 225 and o <= 243 then
			a = a(e)
			a.Name = p
			b = up[1].value
			e = b[j]
			o = ((e and (220)) or (105))
		elseif o == 244 then
			o = ((e and (o + (-64))) or (o + (-99)))
		elseif o >= 245 then
			e(b)
			o = (((g > _) and (479 - o)) or (180))
		else
			break
		end
	end
	end
end

fn_nb = function(up)
	return function(i)
	local g, o, _, q, r, a, j, p, l, n, k, d, m, b, c, s
	o = 214
	while true do
		if o <= 11 then
			b = b(k, d)
			o = (((q >= n) and (229 - o)) or (o + 103))
		elseif o == 12 then
			return
		elseif o >= 13 and o <= 24 then
			k(d)
			o = (((q < n) and (185)) or (29))
		elseif o == 25 then
			o = ((k and (o + 211)) or (o + 148))
		elseif o >= 26 and o <= 28 then
			s, k, o, b = a.FindFirstChild, "Handle", (4131 / o), a
		elseif o == 29 then
			d = up[4].value
			k = d.CG
			s.CollisionGroup = k
			d = "Head"
			k = (a == d)
			o = ((k and (o + (-4))) or (o + 156))
		elseif o >= 30 and o <= 33 then
			k, o, b, s = "Accessory", 40, a, a.IsA
		elseif o >= 34 and o <= 40 then
			s = s(b, k)
			o = ((s and (27)) or (188 - o))
		elseif o >= 41 and o <= 45 then
			b = b(k, d)
			o = (((q <= n) and (148)) or (218))
		elseif o >= 46 and o <= 53 then
			s = s(b, k)
			b = s
			o = ((b and (83)) or (218))
		elseif o >= 54 and o <= 66 then
			j, c, l = j(c)
			j, c, l = iter(j, c, l)
			r, a = j(c, l)
			l = r
			o = (((l == nil) and (152)) or (134))
		elseif o >= 67 and o <= 71 then
			o, b, d, k = 11, s.IsA, "BasePart", s
		elseif o >= 72 and o <= 74 then
			k = up[2].value
			m, o, b = up[4].value, 80, k[a]
			d = m.HBS
			k = (b * d)
			s.Size = k
			d = m
			k = d.Msl
			s.Massless = k
			d = m
			k = d.CC
			s.CanCollide = k
			d = m
			k = d.HTr
			s.Transparency = k
			m, d, k = "CustomPhysicalProperties", s, s.FindFirstChild
		elseif o == 75 then
			k, o, d, b, m, g = s, (o + 16), a, up[5].value, i, i
		elseif o >= 76 and o <= 78 then
			b = true
			s.Massless = b
			b = false
			s.CanCollide = b
			k = up[4].value
			o, b = 148, k.CG
			s.CollisionGroup = b
		elseif o >= 79 and o <= 80 then
			k = k(d, m)
			o = ((k and (300 - o)) or (149))
		elseif o >= 81 and o <= 82 then
			return
		elseif o == 83 then
			o, b, d, k = (o + (-38)), s.IsA, "BasePart", s
		elseif o >= 84 and o <= 91 then
			b(k, d, m, g)
			o = (((_ <= p) and (81)) or (11557 / o))
		elseif o >= 92 and o <= 102 then
			o, c = 138, pack(c(l))
		elseif o >= 103 and o <= 104 then
			o, b, s, k = (156 - o), i, i.FindFirstChild, a
		elseif o == 105 then
			o, d, k = 21, s, up[6].value
		elseif o >= 106 and o <= 108 then
			o, k, b, d = (317 - o), s, s.IsA, "BasePart"
		elseif o >= 109 and o <= 113 then
			o = ((b and (o + (-31))) or (148))
		elseif o == 114 then
			o = ((b and (o + 140)) or (287 - o))
		elseif o >= 115 and o <= 133 then
			r, a = j(c, l)
			l = r
			o = (((l == nil) and (178)) or (103))
		elseif o == 134 then
			q, o, s, n, b, k = 27, (o + 10), i.FindFirstChild, 39, i, a
		elseif o >= 135 and o <= 143 then
			j, c, l = j(unpack(c))
			j, c, l = iter(j, c, l)
			r, a = j(c, l)
			l = r
			o = (((l == nil) and (12)) or (33))
		elseif o == 144 then
			s = s(b, k)
			b = s
			o = ((b and (215 - o)) or (114))
		elseif o >= 145 and o <= 148 then
			r, a = j(c, l)
			l = r
			o = (((l == nil) and (12)) or (181 - o))
		elseif o == 149 then
			m, d, o, g, q, n = s, s.FindFirstChild, 246, "NoCollisionConstraint", 238, 80
		elseif o >= 150 and o <= 152 then
			n, o, j, c, q = 130, 197, ipairs, up[3].value, 216
		elseif o >= 153 and o <= 172 then
			s = s(b, k)
			b = s
			o = ((b and (o + (-45))) or (109))
		elseif o == 173 then
			r, a = j(c, l)
			l = r
			o = (((l == nil) and (26296 / o)) or (o + (-39)))
		elseif o >= 174 and o <= 178 then
			c, o, j, l = i.GetChildren, 99, ipairs, i
		elseif o >= 179 and o <= 185 then
			d = "Torso"
			k = (a == d)
			o = (((_ < p) and (25)) or (34225 / o))
		elseif o >= 186 and o <= 196 then
			p, o, _, j, c = 156, (o + (-125)), 146, ipairs, up[1].value
		elseif o == 197 then
			j, c, l = j(c)
			j, c, l = iter(j, c, l)
			r, a = j(c, l)
			l = r
			o = (((l == nil) and (o + (-19))) or (o + (-94)))
		elseif o >= 198 and o <= 209 then
			o, b = (22781 / o), b(k, d)
		elseif o == 214 then
			j = (not i)
			o = ((j and (81)) or (191))
		elseif o >= 218 and o <= 219 then
			_, p = 158, 70
			o = ((b and (293 - o)) or (345 - o))
		elseif o == 220 then
			k = nil
			s.CustomPhysicalProperties = k
			o = (((q <= n) and (o + (-191))) or (149))
		elseif o >= 221 and o <= 235 then
			b, k = up[2].value, s.Size
			o, b[a] = 72, k
		elseif o >= 236 and o <= 245 then
			o, k = 173, false
			s.CanCollide = k
		elseif o == 246 then
			d = d(m, g)
			k = (not d)
			o = ((k and (o + (-141))) or (29))
		elseif o >= 247 then
			n, d, q = 90, up[2].value, 111
			k = d[a]
			b = (not k)
			o = ((b and (230)) or (326 - o))
		else
			break
		end
	end
	end
end

fn_Xc = function(up)
	return function(i)
	local k, e, l, n, r, g, _, d, q, c, b, a, j, o
	o = 56
	while true do
		if o <= 9 then
			o = ((b and (o + 42)) or (143))
		elseif o >= 10 and o <= 38 then
			k, o, b = e, (o + 126), e.Destroy
		elseif o == 39 then
			r, a = j(c, l)
			l = r
			o = (((l == nil) and (162)) or (281 - o))
		elseif o >= 40 and o <= 47 then
			b = b(k, d)
			o = (((g >= q) and (142)) or (396 / o))
		elseif o >= 48 and o <= 50 then
			o, l, c, j = 73, i, i.GetChildren, ipairs
		elseif o == 51 then
			k = up[2].value
			b = k[a]
			o = (((n >= _) and (7905 / o)) or (143))
		elseif o == 56 then
			j = (not i)
			o = ((j and (216)) or (218))
		elseif o >= 57 and o <= 60 then
			b = b(k, d)
			o = ((b and (204 - o)) or (o + 152))
		elseif o >= 61 and o <= 72 then
			j, c, l = j(c)
			j, c, l = iter(j, c, l)
			r, a = j(c, l)
			l = r
			o = (((l == nil) and (3168 / o)) or (279 - o))
		elseif o == 73 then
			o, c = 249, pack(c(l))
		elseif o >= 74 and o <= 75 then
			r, a = j(c, l)
			l = r
			o = (((l == nil) and (o + (-27))) or (213))
		elseif o >= 76 and o <= 81 then
			o, b, _, e, n, k = (o + 17), i, 194, i.FindFirstChild, 9, a
		elseif o >= 82 and o <= 87 then
			j, c, l = j(c)
			j, c, l = iter(j, c, l)
			r, a = j(c, l)
			l = r
			o = (((l == nil) and (92)) or (7047 / o))
		elseif o >= 88 and o <= 92 then
			g, j, q, o, c = 31, ipairs, 77, (o + (-26)), up[3].value
		elseif o >= 93 and o <= 98 then
			e = e(b, k)
			b = e
			o = ((b and (217)) or (9))
		elseif o >= 99 and o <= 131 then
			e(b)
			o = (((g < q) and (39)) or (217))
		elseif o >= 132 and o <= 142 then
			k = up[2].value
			b = k[a]
			e.Size = b
			o = (((n < _) and (297 - o)) or (81))
		elseif o == 143 then
			o = ((b and (196)) or (212))
		elseif o == 144 then
			k, o, d = b.Destroy, 192, b
		elseif o >= 145 and o <= 155 then
			_, k, n = 247, "Head", 254
			b = (a ~= k)
			o = ((b and (o + 65)) or (172))
		elseif o >= 156 and o <= 158 then
			o = 75
			b(k)
		elseif o == 159 then
			e = e(b, k)
			o = ((e and (185)) or (39))
		elseif o >= 160 and o <= 171 then
			return
		elseif o == 172 then
			e.CanCollide = b
			o, b, d, k = 60, e.FindFirstChild, "NoCollisionConstraint", e
		elseif o >= 173 and o <= 191 then
			b, o, e = a, (24235 / o), a.Destroy
		elseif o == 192 then
			o = 212
			k(d)
		elseif o >= 193 and o <= 211 then
			b, d, n, _ = e.Size, up[2].value, 168, 244
			k = d[a]
			o = (((b ~= k) and (142)) or (155))
		elseif o == 212 then
			r, a = j(c, l)
			l = r
			o = (((l == nil) and (19504 / o)) or (81))
		elseif o == 213 then
			k = "_Visual"
			o, e, k, b = (454 - o), i.FindFirstChild, (a .. k), i
		elseif o >= 214 and o <= 216 then
			return
		elseif o == 217 then
			o, k, d, b = (o + (-173)), e, "BasePart", e.IsA
		elseif o == 218 then
			o, c, q, j, g = (o + (-131)), up[1].value, 127, ipairs, 47
		elseif o >= 219 and o <= 220 then
			k = "Torso"
			b = (a ~= k)
			o = (((n <= _) and (51)) or (o + (-48)))
		elseif o >= 221 and o <= 241 then
			e = e(b, k)
			o = ((e and (32)) or (18075 / o))
		elseif o == 242 then
			e, k = a.Name, "_Visual$"
			o, e, b = (401 - o), e.match, e
		elseif o >= 243 then
			j, c, l = j(unpack(c))
			j, c, l = iter(j, c, l)
			r, a = j(c, l)
			l = r
			o = (((l == nil) and (o + (-87))) or (o + (-7)))
		else
			break
		end
	end
	end
end

fn_Fd = function(up)
	return function(i)
	local j, e, _, d, b, g, c, a
	_ = 67
	while true do
		if _ <= 12 then
			c, e, b, j = true, 204, 245, up[2].value
			j[i] = c
			j = i.Character
			c = j
			_ = ((c and (57)) or (149))
		elseif _ >= 13 and _ <= 53 then
			d, c, _, a = i.CharacterAdded, up[5].value, 62, fn_xf({h[4], h[6], h[7], h[3]})
			d, g = d.Connect, d
		elseif _ == 54 then
			d = up[5].value
			c = d[i]
			c, _, d = c.Disconnect, 150, c
		elseif _ >= 55 and _ <= 61 then
			c = up[4].value
			_ = (((e >= b) and (169)) or (206 - _))
		elseif _ == 62 then
			d = d(g, a)
			c[i] = d
			return
		elseif _ == 67 then
			j = up[1].value
			_ = (((i == j) and (232)) or (111))
		elseif _ >= 68 and _ <= 71 then
			_ = ((c and (12070 / _)) or (_ + 60))
		elseif _ >= 72 and _ <= 111 then
			c = up[2].value
			j = c[i]
			_ = ((j and (13431 / _)) or (1332 / _))
		elseif _ >= 112 and _ <= 121 then
			return
		elseif _ >= 122 and _ <= 142 then
			d = up[5].value
			c = d[i]
			_ = ((c and (7074 / _)) or (37))
		elseif _ == 143 then
			_ = 131
			c(d)
		elseif _ >= 144 and _ <= 149 then
			e = 170
			_ = ((c and (25181 / _)) or (10579 / _))
		elseif _ >= 150 and _ <= 168 then
			_ = 37
			c(d)
		elseif _ == 169 then
			g, d = 0, up[6].value
			c = (d > g)
			_ = (((e < g) and (339 - _)) or (71))
		elseif _ == 170 then
			_, c, d = 143, up[3].value, j
		elseif _ >= 171 then
			return
		else
			break
		end
	end
	end
end

fn_Ea = function()
	return function()
	local i, e, j, a, _, b, d, c, g
	_ = 243
	while true do
		if _ == 29 then
			j(c, d)
			_ = (((e <= b) and 89) or 243)
		elseif _ == 35 then
			_, j, d, c = 29, i.RegisterCollisionGroup, "FFACharacters", i
		elseif _ == 49 then
			j(c, d, g, a)
			return
		elseif _ == 89 then
			d = "FFACharacters"
			a, c, g, _, j = true, i, d, 49, i.CollisionGroupSetCollidable
		elseif _ == 162 then
			c = c(d, g)
			j = (not c)
			_ = ((j and 35) or (89))
		elseif _ == 168 then
			i = i(j, c)
			_, g, c, d = 162, "FFACharacters", i.IsCollisionGroupRegistered, i
		elseif _ == 243 then
			e, i, c, b = 104, game, "PhysicsService", 240
			_, i, j = 168, i.GetService, i
		else
			break
		end
	end
	end
end

fn_zd = function(up)
	return function()
	local g, l, a, _, j, e, c, i, b, k
	_ = 170
	while true do
		if _ == 3 then
			i = up[3].value
			_, i, j = 28, i.Disconnect, i
		elseif _ >= 4 and _ <= 27 then
			l, g = i(j, c)
			c = l
			_ = (((c == nil) and (97)) or (76))
		elseif _ == 28 then
			i(j)
			_ = (((b < k) and 35) or 189)
		elseif _ == 35 then
			_, j = 225, up[4].value
			i, c = j.PlayerAdded, up[11].value
			j, i = i, i.Connect
		elseif _ == 74 then
			i, j, c = i(unpack(j))
			i, j, c = iter(i, j, c)
			l, g = i(j, c)
			c = l
			_ = (((c == nil) and 97) or (76))
		elseif _ >= 75 and _ <= 96 then
			a, _, e = up[11].value, (12996 / _), g
		elseif _ == 97 then
			k, i, b = 229, up[3].value, 218
			_ = ((i and 3) or 35)
		elseif _ == 101 then
			j = j(c, l)
			up[5].value = j
			return
		elseif _ == 102 then
			i = 0
			i = {value = i}
			_, c = 101, up[7].value
			j, l = c.Heartbeat, fn_tf({h[6], h[2], h[10], i, h[8], h[4], h[12]})
			c, j = j, j.Connect
		elseif _ == 139 then
			i(j, c)
			i = up[5].value
			_ = ((i and (189)) or (102))
		elseif _ == 170 then
			j, k, b = {}, 5, 232
			i = j
			i, _, j, up[1].value = pcall, 175, up[9].value, i
		elseif _ == 171 then
			a(e)
			_ = (((b <= k) and (174 - _)) or (26))
		elseif _ == 175 then
			i(j)
			i, _, j = ipairs, 212, up[4].value
			j, c = j.GetPlayers, j
		elseif _ == 188 then
			_ = 102
			i(j)
		elseif _ == 189 then
			_, i = 188, up[5].value
			j, i = i, i.Disconnect
		elseif _ == 212 then
			_, j = 74, pack(j(c))
		elseif _ == 225 then
			i = i(j, c)
			_, j, up[3].value = 139, up[4].value, i
			i, c = j.PlayerRemoving, fn_uf({h[1]})
			i, j = i.Connect, i
		else
			break
		end
	end
	end
end

fn_sa = function(up)
	return function(e)
	local c, b, d, _
	_ = 128
	while true do
		if _ == 128 then
			e = {value = e}
			_, b, d = 164, e.value.CharacterAdded, fn_ie({e, a[1], a[2], a[4], a[3]})
			c, b = b, b.Connect
		elseif _ == 164 then
			b(c, d)
			return
		else
			break
		end
	end
	end
end

fn_mc = function(up)
	return function()
	local l, g, d, a, c, k, _, i, j, e
	_ = 246
	while true do
		if _ <= 10 then
			a(e)
			_ = (((k < d) and (1200 / _)) or (253))
		elseif _ >= 11 and _ <= 73 then
			_ = (13797 / _)
			a(e)
		elseif _ >= 74 and _ <= 113 then
			a = g.value.Character
			_ = ((a and (23165 / _)) or (_ + 7))
		elseif _ >= 114 and _ <= 120 then
			e = task
			_, e, a = (8760 / _), fn_Oe({g, h[3]}), e.spawn
		elseif _ == 156 then
			i, j, c = i(unpack(j))
			i, j, c = iter(i, j, c)
			l, g = i(j, c)
			c = l
			_ = (((c == nil) and (217)) or (253))
		elseif _ == 157 then
			_, j = 156, pack(j(c))
		elseif _ == 189 then
			l, g = i(j, c)
			c = l
			_ = (((c == nil) and (_ + 28)) or (253))
		elseif _ >= 190 and _ <= 216 then
			_, a, e = (_ + (-195)), up[3].value, g.value.Character
		elseif _ >= 217 and _ <= 245 then
			return
		elseif _ == 246 then
			d, j, k, i = 243, up[1].value, 109, ipairs
			_, j, c = 157, j.GetPlayers, j
		elseif _ >= 247 then
			g = {value = g}
			a = up[2].value
			_ = (((g.value ~= a) and (113)) or (189))
		else
			break
		end
	end
	end
end

fn_Ac = function(up)
	return function(e, b)
	local d, c, _
	_ = 171
	while true do
		if _ == 42 then
			c = c(d)
			return c
		elseif _ == 171 then
			e = {value = e}
			_, e[2] = 42, e
			b = {value = b}
			d, c = fn_We({e, b, a[1]}), pcall
		else
			break
		end
	end
	end
end

fn_Ud = function(up)
	return function(i)
	local a, m, c, e, _, k, l, b, n, d, j
	_ = 80
	while true do
		if _ <= 7 then
			j, c, l = j(unpack(c))
			j, c, l = iter(j, c, l)
			n, a = j(c, l)
			l = n
			_ = (((l == nil) and (36)) or (1309 / _))
		elseif _ >= 8 and _ <= 52 then
			j = (not i)
			_ = ((j and (148)) or (2088 / _))
		elseif _ == 53 then
			j, _, l = up[2].value, (4770 / _), up[1].value
			l, c = i, l.Frame
		elseif _ >= 54 and _ <= 58 then
			return
		elseif _ == 80 then
			m, d, c = 137, 217, up[1].value
			j = (not c)
			_ = ((j and (174)) or (144))
		elseif _ >= 81 and _ <= 90 then
			j(c, l)
			j, _, l = ipairs, (16200 / _), up[1].value
			c = l.Frame
			c, l = c.GetDescendants, c
		elseif _ >= 91 and _ <= 129 then
			return
		elseif _ == 130 then
			n, a = j(c, l)
			l = n
			_ = (((l == nil) and (36)) or (317 - _))
		elseif _ >= 131 and _ <= 144 then
			l = up[1].value
			c = l.Frame
			j = (not c)
			_ = (((d >= m) and (_ + 30)) or (53))
		elseif _ >= 145 and _ <= 148 then
			c = {}
			j = c
			_, up[3].value = (206 - _), j
		elseif _ >= 149 and _ <= 173 then
			_ = (_ + (-19))
			e(b, k)
		elseif _ == 174 then
			_ = ((j and (95)) or (_ + (-121)))
		elseif _ >= 175 and _ <= 180 then
			_, c = (_ + (-173)), pack(c(l))
		elseif _ >= 181 then
			k, _, e, b = i, (27863 / _), up[2].value, a
		else
			break
		end
	end
	end
end

fn_Sa = function(up)
	return function(i)
	local _, c, d, e, a, j
	_ = 143
	while true do
		if _ == 14 then
			_ = ((c and 195) or (85))
		elseif _ == 30 then
			_, d = 14, 200
			c = (j <= d)
		elseif _ == 34 then
			j = j(c)
			c = j
			_ = ((c and 119) or 187)
		elseif _ == 85 then
			return
		elseif _ == 119 then
			_, d = 187, 0
			c = (j > d)
		elseif _ == 143 then
			a, j, c, _, e = 156, tonumber, i, 34, 78
		elseif _ == 187 then
			_ = ((c and 30) or 14)
		elseif _ == 195 then
			up[1].value = j
			_ = (((a >= e) and 85) or (30))
		else
			break
		end
	end
	end
end

fn_ha = function(up)
	return function(i)
	local c, a, _, g, b, d
	_ = 176
	while true do
		if _ == 29 then
			c = c(d, g, a)
			up[1].value = c
			return
		elseif _ == 50 then
			_, d = 29, d(g)
			a, g = 10, 1
		elseif _ == 60 then
			_, d = 50, math
			g, c = d, d.clamp
			g, d = b, g.floor
		elseif _ == 78 then
			_, b = 60, 5
		elseif _ == 176 then
			c, _, b = i, 205, tonumber
		elseif _ == 205 then
			b = b(c)
			_ = ((b and (60)) or 78)
		else
			break
		end
	end
	end
end

fn_z = function(up)
	return function()
	local _, c, a, d, i, g, b
	_ = 226
	while true do
		if _ == 45 then
			b(c)
			_ = (((g > a) and 60) or (94))
		elseif _ == 60 then
			c = task
			c, _, b = fn__e({h[2], i}), 45, c.spawn
		elseif _ == 94 then
			return
		elseif _ == 195 then
			_, i = 245, i(b, c, d)
			b, c, d, i = i, "%s+$", "", i.gsub
		elseif _ == 226 then
			g, i, _, d, a, c = 93, up[1].value, 195, "", 226, "^%s+"
			i, b = i.gsub, i
		elseif _ == 245 then
			i = i(b, c, d)
			i = {value = i}
			b = ""
			_ = (((i.value ~= b) and 60) or (94))
		else
			break
		end
	end
	end
end

fn_Gd = function()
	return function()
	return
	end
end

fn_Lb = function(up)
	return function()
	local i, d, a, c, g, b, _
	_ = 192
	while true do
		if _ == 122 then
			g = g(a)
			d, c, _, g = c, c.SetTitle, 174, (g .. b)
		elseif _ == 147 then
			b = b(c)
			_, c = 122, 0
			a, g, up[2].value, c, up[1].value = "fps", up[3].value, i, up[4].value, c
		elseif _ == 172 then
			c = math
			c, g, b = up[1].value, up[2].value, c.floor
			_, d = 147, (i - g)
			c = (c / d)
		elseif _ == 174 then
			_ = 234
			c(d, g)
		elseif _ == 186 then
			i = i()
			c = up[2].value
			b, c = (i - c), 1
			_ = (((b >= c) and 172) or (234))
		elseif _ == 192 then
			_, b, c = 186, up[1].value, 1
			i = (b + c)
			up[1].value, i = i, tick
		elseif _ == 234 then
			return
		else
			break
		end
	end
	end
end

fn_va = function(up)
	return function()
	local j, k, c, d, l, a, i, g, e, _
	_ = 22
	while true do
		if _ <= 7 then
			_, g = 175, "بدور على سيرفر..."
		elseif _ == 22 then
			i, d, k, c = game, 29, 53, "HttpService"
			i, _, j = i.GetService, 52, i
		elseif _ == 43 then
			c()
			return
		elseif _ == 52 then
			i = i(j, c)
			i = {value = i}
			_, l, j, a, g = 119, {}, up[1].value, "searchingServer", up[2].value
		elseif _ >= 53 and _ <= 80 then
			g = "Searching for server..."
			_ = (((k > d) and (243)) or (160 - _))
		elseif _ == 119 then
			g = g(a)
			l.Title = g
			e = _G
			a, e = e.SelectedLanguage, "Arabic"
			g = (a == e)
			_ = ((g and (7)) or (175))
		elseif _ >= 120 and _ <= 126 then
			j(c, l)
			j = fn_je({i, h[1], h[4], h[2], h[3]})
			_, c = 43, j
		elseif _ >= 127 and _ <= 175 then
			_ = ((g and (42525 / _)) or (80))
		elseif _ >= 176 then
			l.Content = g
			g = 5
			l.Duration = g
			_, j, c = (_ + (-117)), j.Notify, j
		else
			break
		end
	end
	end
end

fn_Y = function(up)
	return function(e)
	up[1].value = e
	return
	end
end

fn_Rd = function(up)
	return function(i)
	local a, m, j, c, b, k, n, d, e, o, g, l
	o = 98
	while true do
		if o <= 4 then
			o, e = 235, a.Parent
		elseif o == 5 then
			j = j(c, l)
			c = 0.5
			j.Intensity = c
			c = 24
			o, j.Size = (104 - o), c
			c = 0.9
			j.Threshold = c
			l = table
			n, c, l = j, l.insert, up[4].value
		elseif o >= 6 and o <= 9 then
			j, c, l = j(c)
			j, c, l = iter(j, c, l)
			n, a = j(c, l)
			l = n
			o = (((l == nil) and (149)) or (702 / o))
		elseif o >= 10 and o <= 38 then
			e(b)
			o = (((m <= g) and (95)) or (o + 165))
		elseif o >= 39 and o <= 73 then
			b, o, e = a, 208, a.Destroy
		elseif o >= 74 and o <= 78 then
			e = a
			o = ((e and (284 - o)) or (8424 / o))
		elseif o >= 79 and o <= 82 then
			j, l = up[2].value, up[3].value
			c = l.Brightness
			j.Brightness = c
			c = l.ClockTime
			j.ClockTime = c
			c = l.ColorShift_Bottom
			o, j.ColorShift_Bottom = (17466 / o), c
			c = l.ColorShift_Top
			j.ColorShift_Top = c
			c = l.OutdoorAmbient
			j.OutdoorAmbient = c
			c = l.GeographicLatitude
			j.GeographicLatitude = c
			j, c = pairs, up[4].value
		elseif o >= 83 and o <= 86 then
			c = c(l, n, a)
			j.ColorShift_Top = c
			l = Color3
			c, l = l.fromRGB, 128
			n = l
			o, a = 101, n
		elseif o >= 87 and o <= 97 then
			o, b, e = (3610 / o), a, a.Destroy
		elseif o == 98 then
			k, d, up[1].value = 195, 70, i
			o = ((i and (125)) or (82))
		elseif o >= 99 and o <= 100 then
			o = (17622 / o)
			c(l, n)
			l = Instance
			l, c, n = "ColorCorrectionEffect", l.new, up[2].value
		elseif o >= 101 and o <= 107 then
			c = c(l, n, a)
			j.OutdoorAmbient = c
			c = 14
			j.ClockTime = c
			c = 45
			j.GeographicLatitude = c
			j, o, c = pairs, 9, up[4].value
		elseif o == 108 then
			o = ((e and (203 - o)) or (203))
		elseif o >= 109 and o <= 113 then
			l(n, a)
			n = Instance
			a, o, l, n = up[2].value, 174, n.new, "SunRaysEffect"
		elseif o >= 114 and o <= 122 then
			c = c(l, n, a)
			o, j.ColorShift_Bottom = 86, c
			l = Color3
			l, a, n, c = 255, 230, 245, l.fromRGB
		elseif o >= 123 and o <= 125 then
			j, k, g, m, o, d, c = up[2].value, 245, 123, 246, 122, 92, 2
			j.Brightness = c
			l = Color3
			c, l = l.fromRGB, 0
			n, a = l, l
		elseif o >= 126 and o <= 148 then
			return
		elseif o == 149 then
			c = {}
			o, j = (o + (-144)), c
			c, up[4].value = Instance, j
			j, c, l = c.new, "BloomEffect", up[2].value
		elseif o >= 150 and o <= 152 then
			c = {}
			j = c
			up[4].value = j
			o = (((k <= d) and (o + (-3))) or (144))
		elseif o >= 153 and o <= 174 then
			o, l = 186, l(n, a)
			n = 0.1
			l.Intensity = n
			n = 1
			l.Spread = n
			a = table
			a, e, n = up[4].value, l, a.insert
		elseif o >= 175 and o <= 185 then
			c = c(l, n)
			o, l = (20114 / o), 0.05
			c.Brightness = l
			l = 0.1
			c.Contrast = l
			l = 0.15
			c.Saturation = l
			n = table
			n, l, a = up[4].value, n.insert, c
		elseif o == 186 then
			o = (330 - o)
			n(a, e)
		elseif o >= 187 and o <= 203 then
			n, a = j(c, l)
			l = n
			o = (((l == nil) and (30247 / o)) or (78))
		elseif o >= 204 and o <= 206 then
			e = a.Parent
			o = (((k < d) and (235)) or (108))
		elseif o >= 207 and o <= 212 then
			o = 242
			e(b)
		elseif o == 213 then
			j, c, l = j(c)
			j, c, l = iter(j, c, l)
			n, a = j(c, l)
			l = n
			o = (((l == nil) and (152)) or (251))
		elseif o >= 214 and o <= 235 then
			o = ((e and (17155 / o)) or (242))
		elseif o >= 236 and o <= 242 then
			n, a = j(c, l)
			l = n
			o = (((l == nil) and (36784 / o)) or (251))
		elseif o >= 243 then
			e = a
			o = ((e and (1)) or (235))
		else
			break
		end
	end
	end
end

fn_ra = function(up)
	return function(i)
	local d, g, a, j, e, _, c
	_ = 88
	while true do
		if _ <= 28 then
			g, a = j(c, d)
			d = g
			_ = (((d == nil) and (54)) or (128))
		elseif _ == 54 then
			return
		elseif _ == 72 then
			e = a.id
			_, up[2].value = 54, e
		elseif _ == 88 then
			_, c, j = 149, up[1].value, ipairs
		elseif _ == 128 then
			e = a.name
			_ = (((e == i) and 72) or (28))
		elseif _ == 149 then
			j, c, d = j(c)
			j, c, d = iter(j, c, d)
			g, a = j(c, d)
			d = g
			_ = (((d == nil) and (54)) or 128)
		else
			break
		end
	end
	end
end

fn_I = function()
	return function()
	return
	end
end

fn_Oa = function(up)
	return function(i)
	local a, g, b, c, d, _
	_ = 56
	while true do
		if _ == 48 then
			c(d)
			_ = (((g >= a) and 56) or 62)
		elseif _ == 56 then
			d, g, c, a, _, b = "face", 80, i, 88, 210, i.FindFirstChild
		elseif _ == 62 then
			return
		elseif _ == 210 then
			b = b(c, d)
			_ = ((b and 223) or (62))
		elseif _ == 223 then
			c = b.Parent
			up[1].value, c, _, d = c, b.Destroy, 48, b
		else
			break
		end
	end
	end
end

fn_Yb = function(up)
	return function(i)
	local j, g, d, _, a, c, e
	_ = 219
	while true do
		if _ <= 26 then
			c = Instance
			c, _, j = "Decal", (1508 / _), c.new
		elseif _ >= 27 and _ <= 29 then
			return
		elseif _ >= 30 and _ <= 57 then
			c = c(d, g)
			_, j = 171, (not c)
		elseif _ == 58 then
			j = j(c)
			c = "face"
			j.Name = c
			c = "rbxasset://textures/face.png"
			j.Texture = c
			j.Parent = i
			_ = (((a >= e) and (219)) or (_ + (-29)))
		elseif _ >= 59 and _ <= 170 then
			d, c, _, g = i, i.FindFirstChild, (6762 / _), "face"
		elseif _ == 171 then
			e, a = 196, 191
			_ = ((j and (26)) or (29))
		elseif _ == 219 then
			j = up[1].value
			_ = ((j and (161)) or (171))
		else
			break
		end
	end
	end
end

fn_ba = function(up)
	return function(i)
	local _, c, g, a, e, j, d
	_ = 153
	while true do
		if _ <= 19 then
			j = j(c)
			c = "HeadlessMesh"
			j.Name = c
			g = Enum
			d = g.MeshType
			c = d.FileMesh
			j.MeshType = c
			_, c = (4009 / _), "rbxassetid://1095708"
			j.MeshId = c
			d = Vector3
			d, c = 0.001, d.new
			g = d
			a = g
		elseif _ >= 20 and _ <= 71 then
			c = Instance
			c, _, j = "SpecialMesh", 19, c.new
		elseif _ == 72 then
			c = c(d, g)
			j = (not c)
			_ = ((j and (69)) or (180 - _))
		elseif _ >= 73 and _ <= 107 then
			j, e = i.Transparency, 120
			j, up[1].value = 1, j
			_, i.Transparency = 213, j
			j = false
			i.CanCollide = j
			j, c = up[2].value, i
		elseif _ == 108 then
			return
		elseif _ == 153 then
			j = (not i)
			_ = ((j and (195)) or (80))
		elseif _ == 195 then
			return
		elseif _ >= 196 and _ <= 211 then
			c = c(d, g, a)
			j.Scale = c
			j.Parent = i
			_ = (((e < d) and (195)) or (108))
		elseif _ >= 212 then
			_ = 72
			j(c)
			c, g, d = i.FindFirstChild, "HeadlessMesh", i
		else
			break
		end
	end
	end
end

fn_s = function(up)
	return function(i)
	local d, b, c, g, a, _
	_ = 86
	while true do
		if _ <= 32 then
			b = b(c, d)
			_ = ((b and (132)) or (199))
		elseif _ == 33 then
			a, g, b = 109, 230, up[1].value
			_ = ((b and (_ + 151)) or (189))
		elseif _ >= 34 and _ <= 44 then
			return
		elseif _ == 86 then
			b = (not i)
			_ = ((b and (44)) or (33))
		elseif _ >= 87 and _ <= 116 then
			b(c)
			d, _, c, b = "HeadlessMesh", (_ + (-92)), i, i.FindFirstChild
		elseif _ >= 117 and _ <= 132 then
			_, c, d = (29172 / _), b.Destroy, b
		elseif _ >= 133 and _ <= 184 then
			b = up[1].value
			i.Transparency = b
			_ = (((g > a) and (373 - _)) or (132))
		elseif _ >= 185 and _ <= 198 then
			a, g, b = 68, 93, true
			i.CanCollide = b
			_, b, c = (_ + (-73)), up[2].value, i
		elseif _ == 199 then
			return
		elseif _ >= 200 then
			c(d)
			_ = (((g >= a) and (_ + (-22))) or (7293 / _))
		else
			break
		end
	end
	end
end

fn_Pa = function(up)
	return function(e)
	local c, b, _, d
	_ = 169
	while true do
		if _ <= 129 then
			_ = (207 - _)
			c(d)
		elseif _ == 130 then
			c = up[1].value
			_ = ((c and (208)) or (161))
		elseif _ >= 131 and _ <= 133 then
			_ = (_ + 22)
			c(d)
		elseif _ >= 134 and _ <= 155 then
			return
		elseif _ >= 156 and _ <= 161 then
			_, d, c = (294 - _), b, up[3].value
		elseif _ == 169 then
			_, c = 225, task
			b, c = c.wait, 0.2
		elseif _ >= 170 and _ <= 208 then
			d, _, c = b, (10816 / _), up[2].value
		elseif _ == 224 then
			b = b(c, d)
			_ = ((b and 130) or (155))
		elseif _ == 225 then
			b(c)
			d, _, b, c = "Head", 224, e.FindFirstChild, e
		else
			break
		end
	end
	end
end

fn_Qa = function(up)
	return function(e)
	local c, d, b, _
	_ = 60
	while true do
		if _ == 31 then
			b(c)
			return
		elseif _ == 60 then
			d, _, c, b = "Head", 68, e, e.WaitForChild
		elseif _ == 68 then
			_ = 31
			b(c, d)
			b, c = up[1].value, e
		else
			break
		end
	end
	end
end

fn_ja = function(up)
	return function(i)
	local c, g, a, b, d, k, e, j, o, m, l, n
	o = 18
	while true do
		if o <= 0 then
			k, o, d, b = e, 150, "CharacterMesh", e.IsA
		elseif o == 18 then
			l, m, o, c, j, g = "Right Leg", 73, 231, i, i.FindFirstChild, 245
		elseif o >= 23 and o <= 42 then
			return
		elseif o == 43 then
			b, k, o, d = e.IsA, e, (o + 96), "SpecialMesh"
		elseif o >= 44 and o <= 68 then
			o = ((b and (9568 / o)) or (101))
		elseif o == 69 then
			l = Instance
			l, o, c = "SpecialMesh", 236, l.new
		elseif o == 70 then
			l = l(n, a, e)
			c.Scale = l
			o, c.Parent = (153 - o), j
			n = table
			n, l, a = up[1].value, n.insert, c
		elseif o >= 71 and o <= 83 then
			l(n, a)
			return
		elseif o == 88 then
			c, l, n = c(unpack(l))
			c, l, n = iter(c, l, n)
			a, e = c(l, n)
			n = a
			o = (((n == nil) and (69)) or (43))
		elseif o == 96 then
			o, c, l, n = 129, ipairs, j.GetChildren, j
		elseif o >= 97 and o <= 101 then
			a, e = c(l, n)
			n = a
			o = (((n == nil) and (69)) or (43))
		elseif o == 129 then
			o, l = 88, pack(l(n))
		elseif o == 139 then
			b = b(k, d)
			o = ((b and (o + (-93))) or (0))
		elseif o >= 140 and o <= 207 then
			o, b = (o + (-104)), b(k, d)
		elseif o >= 208 and o <= 221 then
			o, k = 222, table
			k, d, b = up[1].value, e, k.insert
		elseif o == 222 then
			b(k, d)
			o = (((m < g) and (o + (-121))) or (o + (-14)))
		elseif o == 231 then
			j = j(c, l)
			c = (not j)
			o = ((c and (23)) or 96)
		elseif o >= 232 then
			c = c(l)
			a = Enum
			n = a.MeshType
			l = n.FileMesh
			c.MeshType = l
			l = "rbxassetid://101851696"
			c.MeshId = l
			l = "rbxassetid://101851254"
			c.TextureId = l
			o, n = (306 - o), Vector3
			n, l = 1, n.new
			a = n
			e = a
		else
			break
		end
	end
	end
end

fn_Db = function(up)
	return function(i)
	local c, a, j, e, d, o, b, k, m, p, g, _, l
	o = 68
	while true do
		if o <= 7 then
			a = a(e, b, k)
			p.Size = a
			a = false
			p.Anchored = a
			p.CanCollide = a
			p.Parent = i
			o, e = (o + 218), table
			b, a, e = p, e.insert, up[1].value
		elseif o >= 8 and o <= 22 then
			o, p = (219 - o), 1
			l.Transparency = p
			a = table
			p, a, e = a.insert, up[1].value, l
		elseif o == 23 then
			l = l(p, a)
			o = ((c and (107)) or (222))
		elseif o >= 24 and o <= 43 then
			c = c(l, p)
			o, l, a, p = (o + (-20)), i.FindFirstChild, "RightFoot", i
		elseif o == 68 then
			g, c, j, o, l, _ = 181, i, i.FindFirstChild, 245, "RightUpperLeg", 248
		elseif o >= 69 and o <= 84 then
			o = (127 - o)
			c(l, p)
			l, c, p = i, i.FindFirstChild, "RightLowerLeg"
		elseif o >= 85 and o <= 92 then
			e(b, k)
			o, b = 138, Instance
			e, b = b.new, "Weld"
		elseif o >= 93 and o <= 107 then
			p = 1
			c.Transparency = p
			a = table
			a, o, e, p = up[1].value, (279 - o), c, a.insert
		elseif o >= 108 and o <= 116 then
			return
		elseif o >= 117 and o <= 148 then
			e = e(b)
			e.Part0 = j
			e.Part1 = p
			k = CFrame
			b, d, k = k.new, (-0.8), 0
			o, m = (o + 48), k
		elseif o >= 149 and o <= 167 then
			a = a(e)
			k = Enum
			b = k.MeshType
			e = b.FileMesh
			a.MeshType = e
			o, e = (241 - o), "rbxassetid://101851696"
			a.MeshId = e
			e = "rbxassetid://101851254"
			a.TextureId = e
			a.Parent = p
			b = table
			k, e, b = a, b.insert, up[1].value
		elseif o == 168 then
			o, a = (386 - o), Instance
			p, a = a.new, "Part"
		elseif o >= 169 and o <= 184 then
			p(a, e)
			o = (((g <= _) and (222)) or (o + (-65)))
		elseif o == 185 then
			o, c = 84, 1
			j.Transparency = c
			l = table
			c, p, l = l.insert, j, up[1].value
		elseif o == 186 then
			b = b(k, d, m)
			e.C0 = b
			o, e.Parent = (36642 / o), p
			k = table
			b, k, d = k.insert, up[1].value, e
		elseif o >= 187 and o <= 197 then
			b(k, d)
			return
		elseif o >= 198 and o <= 208 then
			o = (376 - o)
			p(a, e)
		elseif o >= 209 and o <= 221 then
			p = p(a)
			e = Vector3
			b, o, e, a = 2, 7, 1, e.new
			k = e
		elseif o >= 222 and o <= 224 then
			o = ((l and (11)) or (37296 / o))
		elseif o == 225 then
			a(e, b)
			e = Instance
			o, a, e = (374 - o), e.new, "SpecialMesh"
		elseif o == 245 then
			j = j(c, l)
			c = (not j)
			o = ((c and (116)) or (185))
		else
			break
		end
	end
	end
end

fn_Fa = function(up)
	return function(i)
	local s, _, c, r, b, a, k, o, m, l, j, q, g, p, d
	o = 164
	while true do
		if o <= 35 then
			m, o, g = d.Destroy, (o + 83), d
		elseif o == 36 then
			r = 0
			l.Transparency = r
			o = (((_ < r) and (96 - o)) or (189 - o))
		elseif o >= 37 and o <= 59 then
			o = ((m and (9)) or (o + 105))
		elseif o == 60 then
			o, s, a, b = 102, r.GetChildren, ipairs, r
		elseif o == 70 then
			o, c, _ = 121, {}, 96
			j = c
			up[1].value, j, c, l = j, i.FindFirstChild, i, "RightUpperLeg"
		elseif o == 86 then
			b, o, s = fn_pe({a}), 162, pcall
		elseif o >= 87 and o <= 91 then
			q, g = "rbxassetid://101851696", d.MeshId
			o, m = (3654 / o), (g == q)
		elseif o == 92 then
			o = (239 - o)
			m(g)
		elseif o >= 93 and o <= 101 then
			a, s, b = a(unpack(s))
			a, s, b = iter(a, s, b)
			k, d = a(s, b)
			b = k
			o = (((b == nil) and (o + 137)) or (o + 112))
		elseif o == 102 then
			o, s = (o + (-3)), pack(s(b))
		elseif o == 104 then
			o, l, c, r = 237, i, i.FindFirstChild, "RightLowerLeg"
		elseif o >= 112 and o <= 120 then
			s = a.value.Parent
			o = (((_ >= p) and (182 - o)) or (200))
		elseif o == 121 then
			j = j(c, l)
			o = ((j and (216)) or 104)
		elseif o == 131 then
			j, c, l = j(c)
			j, c, l = iter(j, c, l)
			r, a = j(c, l)
			l = r
			o = (((l == nil) and 70) or 251)
		elseif o >= 132 and o <= 145 then
			r = r(a, s)
			o = ((r and (o + (-78))) or (o + 98))
		elseif o == 146 then
			o, l = (o + 44), 0
			c.Transparency = l
		elseif o >= 147 and o <= 152 then
			k, d = a(s, b)
			b = k
			o = (((b == nil) and (236)) or (211))
		elseif o == 153 then
			s, a, o, r = "Right Leg", i, 138, i.FindFirstChild
		elseif o >= 154 and o <= 162 then
			o = (366 - o)
			s(b)
		elseif o == 164 then
			o, c, _, p, j = 131, up[1].value, 50, 94, pairs
		elseif o == 188 then
			l = l(r, a)
			o = ((l and (36)) or (153))
		elseif o == 189 then
			m = m(g, q)
			o = ((m and (o + (-102))) or (42))
		elseif o == 190 then
			a, _, o, r, l = "RightFoot", 59, 188, i, i.FindFirstChild
		elseif o >= 191 and o <= 203 then
			o = ((s and (86)) or (40800 / o))
		elseif o >= 204 and o <= 210 then
			r, a = j(c, l)
			l = r
			o = (((l == nil) and (70)) or (251))
		elseif o == 211 then
			g, m, o, q = d, d.IsA, 189, "SpecialMesh"
		elseif o >= 212 and o <= 216 then
			c = 0
			j.Transparency = c
			o = (((_ >= c) and (104)) or (o + (-130)))
		elseif o >= 217 and o <= 236 then
			return
		elseif o == 237 then
			c = c(l, r)
			o = ((c and (146)) or 190)
		elseif o == 251 then
			a = {value = a}
			s = a.value
			o = ((s and (112)) or (200))
		else
			break
		end
	end
	end
end

fn_qc = function(up)
	return function(i)
	local a, l, _, g, b, j, k, c
	_ = 58
	while true do
		if _ == 3 then
			_ = 196
			c(l)
		elseif _ == 6 then
			c, k, b, a = j.RigType, 3, 142, Enum
			g = a.HumanoidRigType
			l = g.R6
			_ = (((c == l) and 20) or 231)
		elseif _ == 20 then
			_, l, c = 3, i, up[2].value
		elseif _ == 49 then
			c(l)
			_ = (((b < k) and (20)) or (196))
		elseif _ == 52 then
			j = j(c, l)
			c = (not j)
			_ = ((c and 150) or 66)
		elseif _ == 58 then
			_, c = 195, task
			j, c = c.wait, 0.2
		elseif _ == 66 then
			c = up[1].value
			_ = ((c and 6) or 246)
		elseif _ == 107 then
			_ = 196
			c(l)
		elseif _ == 150 then
			return
		elseif _ == 195 then
			j(c)
			l, _, j, c = "Humanoid", 52, i.FindFirstChildOfClass, i
		elseif _ == 196 then
			return
		elseif _ == 231 then
			l, _, c = i, 49, up[4].value
		elseif _ == 246 then
			_, c, l = 107, up[3].value, i
		else
			break
		end
	end
	end
end

fn_U = function(up)
	return function(e)
	local d, b, c, _
	_ = 98
	while true do
		if _ == 98 then
			d, c, _, b = "Humanoid", e, 222, e.WaitForChild
		elseif _ == 111 then
			b(c)
			return
		elseif _ == 222 then
			b(c, d)
			_, b, c = 111, up[1].value, e
		else
			break
		end
	end
	end
end

fn_Bd = function(up)
	return function(i)
	local d, k, l, a, m, e, b, c, n, j, _
	_ = 249
	while true do
		if _ <= 14 then
			j()
			c = up[4].value
			j = (not c)
			_ = ((j and (232 / _)) or (174))
		elseif _ == 15 then
			_ = (2610 / _)
			j(c)
		elseif _ >= 16 and _ <= 31 then
			_, j = 1, up[9].value
		elseif _ >= 32 and _ <= 54 then
			_ = (69 - _)
			j()
			c, j = fn_wf({h[3]}), pcall
		elseif _ >= 55 and _ <= 83 then
			_, n = (227 - _), n(a)
			l.Content = n
			n = 3
			l.Duration = n
			j, c = j.Notify, j
		elseif _ >= 84 and _ <= 93 then
			return
		elseif _ >= 94 and _ <= 113 then
			j = up[6].value
			_ = ((j and (13334 / _)) or (178))
		elseif _ >= 114 and _ <= 118 then
			_, j = (286 - _), up[6].value
			j, c = j.Disconnect, j
		elseif _ >= 119 and _ <= 144 then
			j(c, l)
			_ = (((e < n) and (_ + (-31))) or (93))
		elseif _ >= 145 and _ <= 167 then
			n = n(a)
			l.Title = n
			_, a, n = (228 - _), "autoStreak", up[7].value
		elseif _ == 168 then
			j(c)
			j = nil
			up[6].value = j
			_ = (((b <= k) and (93)) or (_ + 10))
		elseif _ >= 169 and _ <= 174 then
			n, j, l, _, a = up[7].value, up[5].value, {}, (25230 / _), "notification"
		elseif _ >= 175 and _ <= 231 then
			j = "idle"
			up[2].value = j
			_ = (((d > m) and (93)) or (249))
		elseif _ == 232 then
			_, j = (_ + (-178)), true
			up[4].value, j = j, up[8].value
		elseif _ == 249 then
			k, up[1].value, m, d, b, e = 59, i, 197, 242, 163, 189
			_ = ((i and (31)) or (113))
		else
			break
		end
	end
	end
end

fn_oa = function(up)
	return function(i)
	local c, d, j, l, k, g, e, b, o, a, m, n
	o = 16
	while true do
		if o <= 5 then
			up[1].value, l = j, _G
			o, c = (945 / o), l.AutoSettings
			c.ROTATION_SPEED = j
			n, a, c, e = {}, up[3].value, up[2].value, "notification"
		elseif o == 16 then
			o, j, g, c = 79, tonumber, 44, i
		elseif o == 58 then
			l = 0
			c = (j > l)
			o = (((g >= l) and (183)) or 58)
		elseif o >= 59 and o <= 70 then
			return
		elseif o == 79 then
			j = j(c)
			c = j
			o = ((c and 58) or 183)
		elseif o >= 80 and o <= 155 then
			o, e = 214, e(b)
			k, m, d = ": ", j, tostring
		elseif o == 183 then
			g = 132
			o = ((c and (5)) or (70))
		elseif o >= 184 and o <= 213 then
			a = a(e)
			o, n.Title = 155, a
			b, e = "rotationSpeed", up[3].value
		elseif o == 214 then
			d = d(m)
			b = (k .. d)
			a = (e .. b)
			n.Content = a
			a = 1.5
			n.Duration = a
			l, o, c = c, 234, c.Notify
		elseif o >= 215 then
			c(l, n)
			o = (((g > a) and (70)) or (58))
		else
			break
		end
	end
	end
end

fn_Od = function(up)
	return function(e)
	local b, d, g, c, _
	_ = 25
	while true do
		if _ == 25 then
			d, g, up[1].value = 61, 228, e
			_ = ((e and (213)) or (234))
		elseif _ >= 26 and _ <= 181 then
			b()
			_ = (((d <= g) and (242)) or (228))
		elseif _ == 182 then
			b(c)
			_, b = 242, nil
			up[2].value = b
		elseif _ >= 183 and _ <= 213 then
			_, b = (320 - _), startAutoJoinLoop
		elseif _ >= 214 and _ <= 233 then
			b = up[2].value
			c, _, b = b, (410 - _), b.Disconnect
		elseif _ == 234 then
			b = up[2].value
			_ = ((b and (228)) or (242))
		elseif _ >= 235 then
			return
		else
			break
		end
	end
	end
end

fn_S = function(up)
	return function()
	local d, g, j, a, i, e, _, c
	_ = 120
	while true do
		if _ <= 14 then
			_ = 116
			i(j)
			i = up[2].value
		elseif _ >= 15 and _ <= 42 then
			i(j)
			_ = (((a > e) and (66)) or (160))
		elseif _ == 43 then
			_, d = (3053 / _), d(g)
			c.Title = d
			d, g = up[3].value, "scriptClosed"
		elseif _ >= 44 and _ <= 66 then
			_, i = (_ + 189), removeArenaESP
		elseif _ >= 67 and _ <= 71 then
			d = d(g)
			c.Content = d
			d = 2
			c.Duration = d
			j, _, i = i, (16472 / _), i.Notify
		elseif _ >= 72 and _ <= 97 then
			i = autoReadyLoop
			_ = ((i and (255 - _)) or (_ + (-29)))
		elseif _ >= 98 and _ <= 115 then
			i = autoJoinConnection
			j, _, i = i, 118, i.Disconnect
		elseif _ == 116 then
			i()
			_, c, g, d, i = (159 - _), {}, "notification", up[3].value, up[4].value
		elseif _ >= 117 and _ <= 119 then
			_ = (_ + (-23))
			i(j)
		elseif _ == 120 then
			e, i, a = 37, autoJoinConnection, 107
			_ = ((i and (98)) or (95))
		elseif _ >= 121 and _ <= 231 then
			i = autoReadyLoop
			_, j, i = 30, i, i.Disconnect
		elseif _ == 232 then
			i(j, c)
			return
		elseif _ >= 233 then
			i()
			i = up[1].value
			_, j, i = (_ + (-241)), i, i.Destroy
		else
			break
		end
	end
	end
end

fn_Gb = function(up)
	return function()
	local b, d, g, e, _, c
	_ = 237
	while true do
		if _ == 0 then
			e, b = up[2].value, up[1].value
			_, e.Position = 201, b
		elseif _ == 64 then
			e = e(b, c, d, g)
			up[1].value, e = e, up[2].value
			_ = ((e and 0) or 201)
		elseif _ == 201 then
			return
		elseif _ == 237 then
			b = UDim2
			b, e, c = 0, b.new, 30
			g, _, d = c, 64, b
		else
			break
		end
	end
	end
end

fn_Ld = function(up)
	return function()
	local b, i, g, k, l, j, c, _, a
	_ = 157
	while true do
		if _ <= 13 then
			i(j, c)
			_ = (((b > l) and (224)) or (157))
		elseif _ >= 14 and _ <= 65 then
			b = 183
			_ = ((l and (66)) or (195))
		elseif _ == 66 then
			c.Content = l
			l = 2
			_, c.Duration = 13, l
			i, j = i.Notify, i
		elseif _ >= 67 and _ <= 107 then
			l = l(g)
			c.Title = l
			a = _G
			g, a = a.SelectedLanguage, "Arabic"
			l = (g == a)
			_ = ((l and (133)) or (50))
		elseif _ >= 108 and _ <= 156 then
			l = "ما فيه مكان محفوظ"
			_ = (((b > k) and (133)) or (50))
		elseif _ == 157 then
			i = up[1].value
			_ = ((i and (217)) or (185))
		elseif _ >= 158 and _ <= 194 then
			i, c, b, k, l, _, g = up[4].value, {}, 55, 154, up[3].value, (_ + (-78)), "notification"
		elseif _ == 195 then
			_, l = 66, "No saved position"
		elseif _ >= 196 and _ <= 205 then
			_ = (45920 / _)
			i(j)
		elseif _ >= 206 and _ <= 217 then
			i, _, j = up[2].value, 205, up[1].value
		elseif _ >= 218 then
			return
		else
			break
		end
	end
	end
end

fn_F = function(up)
	return function(i)
	local a, n, _, k, m, l, j, c, e, d
	_ = 45
	while true do
		if _ <= 29 then
			n = "تم إيقاف اوتو جراب بومب"
			_ = (((k < d) and (214)) or (136))
		elseif _ == 30 then
			n = "Auto Grab Bomb disabled"
			_ = (((k < d) and (47)) or (30))
		elseif _ >= 31 and _ <= 38 then
			j(c, l)
			_ = (((k >= n) and (1634 / _)) or (78 - _))
		elseif _ >= 39 and _ <= 42 then
			_, j = (_ + 97), up[3].value
			j, c = j.Disconnect, j
		elseif _ == 43 then
			return
		elseif _ == 45 then
			up[1].value, k, d = i, 252, 36
			_ = ((i and (238)) or (176))
		elseif _ == 47 then
			_, l.Title = 144, n
			n = ""
			l.Content = n
			n = 3
			l.Duration = n
			j, c = j.Notify, j
		elseif _ >= 48 and _ <= 53 then
			j()
			e, l, j = _G, {}, up[4].value
			a, e = e.SelectedLanguage, "Arabic"
			n = (a == e)
			_ = ((n and (_ + 53)) or (6413 / _))
		elseif _ >= 54 and _ <= 105 then
			j, k, l, d, e = up[4].value, 190, {}, 87, _G
			a, e = e.SelectedLanguage, "Arabic"
			n = (a == e)
			_ = ((n and (23)) or (136))
		elseif _ == 106 then
			n = "تم تفعيل اوتو جراب بومب"
			_ = (((k < d) and (40)) or (121))
		elseif _ >= 107 and _ <= 127 then
			d, k, m = 248, 137, 43
			_ = ((n and (214)) or (249 - _))
		elseif _ == 128 then
			n = "Auto Grab Bomb enabled"
			_ = (((d > m) and (342 - _)) or (256 - _))
		elseif _ >= 129 and _ <= 136 then
			d, k = 243, 124
			_ = ((n and (_ + (-89))) or (166 - _))
		elseif _ == 137 then
			j(c)
			_, j = (212 - _), nil
			up[3].value = j
		elseif _ >= 138 and _ <= 175 then
			_ = 43
			j(c, l)
		elseif _ == 176 then
			j = up[3].value
			_ = ((j and (216 - _)) or (75))
		elseif _ >= 177 and _ <= 214 then
			_, l.Title = (252 - _), n
			n = ""
			l.Content = n
			n = 3
			l.Duration = n
			j, c = j.Notify, j
		elseif _ >= 215 then
			_, j = 53, up[2].value
		else
			break
		end
	end
	end
end

fn__b = function(up)
	return function()
	local k, i, g, j, _, b, l, m, r, e, a, d, c, n, o
	o = 219
	while true do
		if o <= 10 then
			o, e = 135, a
		elseif o >= 11 and o <= 39 then
			a = c.MoveDirection
			k, b = 0, a.Magnitude
			e = (b > k)
			o = ((e and (10)) or (4050 / o))
		elseif o == 40 then
			k, _, n = Vector3, 28, 97
			m, o, b, d = 24, 174, k.new, e.X
			m, d, k, g = e.Z, up[4].value, (d * m), 24
			m = (m * g)
		elseif o >= 41 and o <= 52 then
			b = up[3].value
			o = (((n < _) and (o + 148)) or (o + 29))
		elseif o >= 53 and o <= 55 then
			o, k = (o + 90), k(d, m, g)
			b.BackgroundColor3 = k
			d, b = Color3, up[3].value
			k, g, d, m = d.fromRGB, 255, 100, 200
		elseif o >= 56 and o <= 77 then
			return
		elseif o == 78 then
			l = l()
			e = Enum
			a = e.RaycastFilterType
			r = a.Exclude
			l.FilterType = r
			a, e = {}, i
			a[1] = e
			r = a
			l.FilterDescendantsInstances = r
			k, e, r = Vector3, j.Position, workspace
			o, d, k, b = 93, (-4), 0, k.new
			m = k
		elseif o >= 79 and o <= 81 then
			o = ((b and (16200 / o)) or (106))
		elseif o >= 82 and o <= 98 then
			b = b(k, d, m)
			o, k, r, a = (12648 / o), l, r.Raycast, r
		elseif o == 99 then
			r = RaycastParams
			o, l = (o + (-21)), r.new
		elseif o >= 100 and o <= 106 then
			return
		elseif o >= 107 and o <= 111 then
			_, n = 78, 223
			o = ((l and (10989 / o)) or (106))
		elseif o >= 112 and o <= 134 then
			b = j.CFrame
			e = b.LookVector
			o = (((n > _) and (40)) or (o + 102))
		elseif o == 135 then
			o = ((e and (40)) or (121))
		elseif o == 136 then
			r = r(a, e, b, k)
			o = ((r and (30)) or (o + (-30)))
		elseif o >= 137 and o <= 145 then
			k = k(d, m, g)
			b.Color = k
			k = task
			b, o, k, d = k.delay, 228, 0.12, fn_ve({h[5], h[3]})
		elseif o >= 146 and o <= 174 then
			b = b(k, d, m)
			j.AssemblyLinearVelocity = b
			o, m = 252, Enum
			d = m.HumanoidStateType
			d, b, k = d.Jumping, c.ChangeState, c
		elseif o >= 175 and o <= 177 then
			o, j = (36639 / o), j(c, l)
			l, c, r = i, i.FindFirstChildOfClass, "Humanoid"
		elseif o >= 178 and o <= 181 then
			c, o, j, l = i, 177, i.FindFirstChild, "HumanoidRootPart"
		elseif o >= 182 and o <= 199 then
			return
		elseif o >= 200 and o <= 206 then
			d, b = Color3, up[5].value
			o, g, m, k, d = (255 - o), 170, 90, d.fromRGB, 30
		elseif o == 207 then
			c = c(l, r)
			l = j
			o = ((l and (o + 16)) or (22977 / o))
		elseif o >= 208 and o <= 218 then
			_, j, n = 92, up[2].value, 15
			i = j.Character
			j = (not i)
			o = ((j and (12600 / o)) or (391 - o))
		elseif o == 219 then
			j = up[1].value
			i = (not j)
			o = ((i and (185)) or (210))
		elseif o >= 220 and o <= 227 then
			l = c
			o = (((n <= _) and (334 - o)) or (o + (-124)))
		elseif o == 228 then
			o = 106
			b(k, d)
		elseif o >= 229 then
			b(k, d)
			b = up[5].value
			o = ((b and (52)) or (333 - o))
		else
			break
		end
	end
	end
end

fn_za = function(up)
	return function()
	local j, e, b, i, _, a, l, g, c, k
	_ = 80
	while true do
		if _ <= 0 then
			j = Instance
			_, j, i = (_ + 148), "ScreenGui", j.new
		elseif _ >= 1 and _ <= 16 then
			c = c(l, g, a, e)
			_, j.Size = (81 - _), c
			c = 1
			j.BackgroundTransparency = c
			c = "JUMP"
			j.Text = c
			l = Color3
			l, c = 255, l.fromRGB
			a, g = l, l
		elseif _ >= 17 and _ <= 43 then
			j = j(c, l)
			_, i.Parent = 44, j
			j = Instance
			j, i = "ImageButton", j.new
		elseif _ == 44 then
			i = i(j)
			_, up[4].value = 157, i
			j, i = "SpecialJumpButton", up[4].value
			i.Name = j
			c = UDim2
			j, l, c = c.new, 72, 0
			g, a = c, l
		elseif _ >= 45 and _ <= 75 then
			j = j(c, l, g)
			_, i.BackgroundColor3 = (_ + 68), j
			j = 0.25
			i.BackgroundTransparency = j
			j = "rbxasset://textures/whiteCircle.png"
			i.Image = j
			c = Color3
			j, c = c.fromRGB, 25
			l, g = c, 35
		elseif _ == 76 then
			c = c(l, g, a)
			j.TextColor3 = c
			g = Enum
			_, l = 217, g.Font
			c = l.GothamBold
			j.Font = c
			c = 15
			j.TextSize = c
			c = up[4].value
			j.Parent = c
			l = c
			c, g = l.MouseButton1Click, up[3].value
			c, l = c.Connect, c
		elseif _ == 80 then
			b, k, i = 31, 113, up[1].value
			_ = ((i and (181)) or (0))
		elseif _ == 116 then
			i = i(j)
			_, c = (16240 / _), UDim
			l, j, c = 0, c.new, 1
		elseif _ == 117 then
			j = j(c, l, g)
			i.ImageColor3 = j
			_, j = (13572 / _), up[1].value
			i.Parent = j
			j = Instance
			i, j = j.new, "UICorner"
		elseif _ >= 118 and _ <= 119 then
			i(j)
			_ = (((b < k) and (119 - _)) or (80))
		elseif _ >= 120 and _ <= 131 then
			j = j(c)
			l = UDim2
			g, l, c = 0, 1, l.new
			_, e, a = (136 - _), g, l
		elseif _ >= 132 and _ <= 140 then
			j = j(c, l)
			i.CornerRadius = j
			j = up[4].value
			_, i.Parent = (_ + 78), j
			c = Instance
			j, c = c.new, "UIStroke"
		elseif _ >= 141 and _ <= 144 then
			c = c(l, g, a)
			j.Color = c
			c = 2.5
			_, j.Thickness = 131, c
			c = up[4].value
			j.Parent = c
			c = Instance
			c, j = "TextLabel", c.new
		elseif _ >= 145 and _ <= 156 then
			_, i = (165 - _), i(j)
			up[1].value = i
			j, i = "SpecialJumpGui", up[1].value
			i.Name = j
			j = false
			i.ResetOnSpawn = j
			l, j = "PlayerGui", up[2].value
			j, c = j.WaitForChild, j
		elseif _ == 157 then
			j = j(c, l, g, a)
			_, i.Size = (27632 / _), j
			c = UDim2
			c, g, j, l = 0.79, 0.65, c.new, 0
			a = l
		elseif _ >= 158 and _ <= 176 then
			j = j(c, l, g, a)
			_, i.Position = 49, j
			c = Color3
			j, c = c.fromRGB, 15
			l, g = c, 20
		elseif _ >= 177 and _ <= 181 then
			i = up[1].value
			_, i, j = (_ + (-62)), i.Destroy, i
		elseif _ >= 182 and _ <= 217 then
			c(l, g)
			return
		elseif _ >= 218 then
			_, j = (31392 / _), j(c)
			up[5].value = j
			j, l = up[5].value, Color3
			a, g, l, c = 255, 140, 0, l.fromRGB
		else
			break
		end
	end
	end
end

fn_Da = function(up)
	return function()
	local c, b, _, e, d
	_ = 56
	while true do
		if _ <= 46 then
			e = nil
			e, up[2].value = nil, e
			up[3].value = e
			return
		elseif _ == 56 then
			d, c, e = 234, 60, up[1].value
			_ = ((e and (169)) or (46))
		elseif _ == 169 then
			e = up[1].value
			b, _, e = e, (_ + 54), e.Destroy
		elseif _ >= 170 then
			e(b)
			e = nil
			up[1].value = e
			_ = (((c > d) and (169)) or (269 - _))
		else
			break
		end
	end
	end
end

fn_Qd = function(up)
	return function(i, j)
	local c, b, a, g, l, k, _
	_ = 113
	while true do
		if _ <= 77 then
			c, a = i.KeyCode, Enum
			g = a.KeyCode
			l = g.Space
			_ = (((c == l) and (213)) or (131))
		elseif _ >= 78 and _ <= 83 then
			return
		elseif _ == 113 then
			k, b = 2, 170
			_ = ((j and (83)) or (77))
		elseif _ >= 114 and _ <= 131 then
			return
		elseif _ >= 132 and _ <= 172 then
			c()
			_ = (((b < k) and (249 - _)) or (303 - _))
		elseif _ >= 173 then
			_, c = 172, up[1].value
		else
			break
		end
	end
	end
end

fn_Ec = function(up)
	return function(i)
	local b, c, e, l, a, k, _, j, d, m, n
	_ = 218
	while true do
		if _ <= 23 then
			_, a = 243, a(e)
			n.Title = a
			e, b = up[3].value, "strafeSpeed"
		elseif _ >= 24 and _ <= 63 then
			d = d(m)
			_, b = (191 - _), (k .. d)
			a = (e .. b)
			n.Content = a
			a = 1.5
			n.Duration = a
			l, c = c, c.Notify
		elseif _ >= 64 and _ <= 130 then
			l = 0
			_, c = 131, (j > l)
		elseif _ == 131 then
			_ = ((c and (187)) or (154))
		elseif _ >= 132 and _ <= 153 then
			_ = 154
			c(l, n)
		elseif _ == 154 then
			return
		elseif _ >= 155 and _ <= 187 then
			up[1].value, l = j, _G
			_, c = 23, l.AutoSettings
			c.STRAFE_SPEED = j
			c, e, n, a = up[2].value, "notification", {}, up[3].value
		elseif _ == 214 then
			j = j(c)
			c = j
			_ = ((c and (64)) or (131))
		elseif _ == 218 then
			_, j, c = 214, tonumber, i
		elseif _ >= 219 then
			e = e(b)
			m, _, k, d = j, 59, ": ", tostring
		else
			break
		end
	end
	end
end

fn_Ta = function(up)
	return function(e)
	local b, _
	_ = 209
	while true do
		if _ <= 19 then
			_ = 50
			b()
		elseif _ >= 20 and _ <= 49 then
			_, b = 19, up[1].value
		elseif _ == 50 then
			return
		elseif _ >= 51 and _ <= 58 then
			b = up[2].value
			_ = ((b and (24)) or (_ + (-8)))
		elseif _ >= 59 and _ <= 190 then
			_ = (186 - _)
			b()
		elseif _ == 191 then
			_, b = 136, up[1].value
		elseif _ == 209 then
			_ = ((e and (191)) or (58))
		else
			break
		end
	end
	end
end

fn_Nd = function(up)
	return function(e)
	local b
	b = up[1].value
	b.flyA = e
	return
	end
end

fn_jd = function(up)
	return function()
	local e, c, i, a, j, d, b, l, o, k, m, r, q, _, n
	o = 99
	while true do
		if o <= 40 then
			k = (c - b)
			o = (((k < j) and (163 - o)) or (238))
		elseif o == 41 then
			o, c = 46, c()
			l, r = pairs, up[1].value
		elseif o == 46 then
			l, r, a = l(r)
			l, r, a = iter(l, r, a)
			e, b = l(r, a)
			a = e
			o = (((a == nil) and 58) or 111)
		elseif o == 58 then
			return i
		elseif o == 99 then
			q, i, c, n = 98, nil, math, 87
			o, c, j = 41, tick, c.huge
		elseif o == 111 then
			_, d = 184, up[2].value
			k = (e ~= d)
			o = ((k and (221)) or 153)
		elseif o == 131 then
			o, j, i = 238, k, e
		elseif o == 153 then
			o = ((k and 190) or 154)
		elseif o == 154 then
			o = ((k and (32)) or 238)
		elseif o == 190 then
			d, m = (c - b), 1.2
			k = (d <= m)
			o = (((_ < m) and 190) or (154))
		elseif o >= 191 and o <= 221 then
			k = b
			o = (((q > n) and (153)) or (154))
		elseif o == 238 then
			e, b = l(r, a)
			a = e
			o = (((a == nil) and 58) or (111))
		else
			break
		end
	end
	end
end

fn_la = function(up)
	return function(i, j, c, t)
	local a, p, n, m, k, g, _, d, o, b, r, s, q, e
	o = 29
	while true do
		if o <= 18 then
			s = s(b, k, d)
			s, r = RaycastParams, (a + s)
			o, a = 117, s.new
		elseif o == 19 then
			o, k = (o + 16), pack(k(d))
		elseif o == 29 then
			r = (not i)
			o = ((r and (63)) or (217))
		elseif o == 35 then
			b, k, d = b(unpack(k))
			b, k, d = iter(b, k, d)
			m, g = b(k, d)
			d = m
			o = (((d == nil) and (186)) or (206))
		elseif o >= 36 and o <= 62 then
			q(n, _)
			o = (((p >= e) and (206)) or (98))
		elseif o == 63 then
			o = ((r and (178)) or (161))
		elseif o >= 64 and o <= 107 then
			m, g = b(k, d)
			d = m
			o = (((d == nil) and (186)) or (20188 / o))
		elseif o == 108 then
			n = table
			o, q, n, _ = (o + (-54)), n.insert, s, g.Character
		elseif o >= 109 and o <= 160 then
			a = a()
			k = Enum
			b = k.RaycastFilterType
			s = b.Exclude
			o, a.FilterType = 19, s
			b, k = {}, i
			b[1] = k
			k, b, s = up[1].value, pairs, b
			d, k = k, k.GetPlayers
		elseif o == 161 then
			a, b = j.Position, Vector3
			b, s, k = 0, b.new, 1
			o, d = (1932 / o), b
		elseif o >= 162 and o <= 185 then
			r = false
			return r
		elseif o == 186 then
			a.FilterDescendantsInstances = s
			b, d, g, m = workspace, r, a, (c * t)
			o, k, b = 200, b, b.Raycast
		elseif o >= 187 and o <= 200 then
			b = b(k, d, m, g)
			d = nil
			k = (b ~= d)
			return k
		elseif o >= 201 and o <= 206 then
			e, p, q = 185, 37, g.Character
			o = ((q and (22248 / o)) or (98))
		elseif o >= 207 then
			o, r = (o + (-154)), (not j)
		else
			break
		end
	end
	end
end

fn_R = function(up)
	return function(i, j, c, d)
	local a, e, g, _
	_ = 240
	while true do
		if _ <= 31 then
			up[1].value, e = g, task
			e, _, a = fn_de({j, i, d, h[2], h[4], c, h[3]}), (145 - _), e.spawn
		elseif _ >= 32 and _ <= 220 then
			a(e)
			return
		elseif _ == 221 then
			return
		elseif _ == 240 then
			i = {value = i}
			j = {value = j}
			_, j[2] = 254, j
			c = {value = c}
			d = {value = d}
			g = tick
		elseif _ == 254 then
			g = g()
			e = up[1].value
			e, a = 0.1, (g - e)
			_ = (((a < e) and (221)) or (31))
		else
			break
		end
	end
	end
end

fn_eb = function(up)
	return function(i, j)
	local _, o, k, n, b, l, r, s, c, m, q, a, d, g
	o = 62
	while true do
		if o == 5 then
			a = 1.5
			o = (((r < a) and (16)) or 141)
		elseif o >= 6 and o <= 16 then
			return c
		elseif o == 33 then
			s, a = 50, l.Unit
			o, l = 141, (a * s)
		elseif o == 38 then
			return b
		elseif o == 62 then
			l, a, c = i.AssemblyLinearVelocity, Vector3, i.Position
			o, a, r, b, s = 225, l.X, a.new, l.Z, 0
		elseif o == 99 then
			n, _, g = l.Unit, 1.2, d.Position
			q = (n * _)
			m = (g - q)
			return m
		elseif o == 107 then
			d = d(m, g, q, n)
			o = ((d and 99) or 38)
		elseif o == 141 then
			o, b = 153, j.Position
			s = (c - b)
			a, b = s.Magnitude, math
			k, s = 42, b.clamp
			d, b, k = 0.42, (a / k), 0.12
		elseif o == 153 then
			s = s(b, k, d)
			k = (l * s)
			d, b = RaycastParams, (c + k)
			o, k = 239, d.new
		elseif o == 225 then
			r = r(a, s, b)
			l = r
			r, a = l.Magnitude, 50
			o = (((r > a) and 33) or 5)
		elseif o == 239 then
			o, k = 107, k()
			g, m, n = i.Parent, {}, up[1].value
			q = n.Character
			m[1], m[2] = g, q
			d = m
			k.FilterDescendantsInstances = d
			g = Enum
			m = g.RaycastFilterType
			d = m.Exclude
			k.FilterType = d
			q, g, n, d = (b - c), c, k, workspace
			m, d = d, d.Raycast
		else
			break
		end
	end
	end
end

fn_jb = function(up)
	return function()
	local g, r, b, k, e, m, i, s, c, q, n, o, d, a, p, t, j
	o = 58
	while true do
		if o == 14 then
			c = up[2].value
			j = c.Character
			o = ((j and 81) or 33)
		elseif o == 33 then
			c = (not j)
			o = ((c and 76) or (123))
		elseif o >= 34 and o <= 35 then
			g, o, m = k.Character, 70, up[3].value
		elseif o >= 36 and o <= 56 then
			return c
		elseif o == 57 then
			p, e, g, o, d = 123, 26, "HumanoidRootPart", (o + 22), k.Character
			d, m = d.FindFirstChild, d
		elseif o == 58 then
			o, i = 86, up[1].value
		elseif o >= 59 and o <= 69 then
			r, a, s = r(a)
			r, a, s = iter(r, a, s)
			b, k = r(a, s)
			s = b
			o = (((s == nil) and (36)) or (213))
		elseif o == 70 then
			m = m(g)
			d = (not m)
			o = (((p > e) and (114)) or (199 - o))
		elseif o == 76 then
			c = nil
			return c
		elseif o >= 77 and o <= 80 then
			d = d(m, g)
			o = ((d and (13272 / o)) or (187 - o))
		elseif o == 81 then
			o, c = 101, up[2].value
			j, t = c.Character, "HumanoidRootPart"
			j, c = j.FindFirstChild, j
		elseif o == 86 then
			i = i()
			j, c = (#i), 0
			o = (((j == c) and (237)) or 14)
		elseif o == 101 then
			o, j = 33, j(c, t)
		elseif o >= 102 and o <= 108 then
			b, k = r(a, s)
			s = b
			o = (((s == nil) and (36)) or (321 - o))
		elseif o >= 109 and o <= 122 then
			o = ((d and (o + (-57))) or (12312 / o))
		elseif o == 123 then
			r, o, c = math, (7257 / o), nil
			a, r, t = i, ipairs, r.huge
		elseif o >= 124 and o <= 167 then
			t, c = m, k
			o = (((p < e) and (57)) or (108))
		elseif o >= 168 and o <= 212 then
			n, q = j.Position, d.Position
			g = (q - n)
			m = g.Magnitude
			o = (((m < t) and (129)) or (108))
		elseif o == 213 then
			d, p, e = k.Character, 226, 203
			o = ((d and (247 - o)) or (327 - o))
		elseif o >= 214 then
			j = nil
			return j
		else
			break
		end
	end
	end
end

fn_hc = function(up)
	return function(i)
	local c, g, d, _, a, b
	_ = 176
	while true do
		if _ == 36 then
			return
		elseif _ >= 37 and _ <= 175 then
			_ = 36
			d(g, a)
		elseif _ == 176 then
			i = {value = i}
			_, i[2] = 230, i
			b, c = pcall, fn_Ne({i, h[1], h[9], h[4], h[8], h[3], h[5], h[7], h[6], h[2], h[10]})
		elseif _ == 230 then
			b, c = b(c)
			d = (not b)
			_ = ((d and (239)) or 36)
		elseif _ >= 231 then
			g, _, d, a = "[PhantomX] onLocalAdded error:", (19837 / _), warn, c
		else
			break
		end
	end
	end
end

fn_Aa = function(up)
	return function(i)
	local e, j, d, c, b, _, g, a
	_ = 112
	while true do
		if _ == 58 then
			j, c = j(c)
			d = (not j)
			_ = ((d and (178)) or 128)
		elseif _ >= 59 and _ <= 110 then
			d(g, a)
			_ = (((e > b) and (112)) or (128))
		elseif _ == 112 then
			_, b, e = 58, 244, 160
			i = {value = i}
			c, j = fn_ne({i, h[1], h[2], h[4], h[3]}), pcall
		elseif _ == 128 then
			return
		elseif _ >= 129 then
			g, a, _, d = "[PhantomX] onLocalRemoved error:", c, 110, warn
		else
			break
		end
	end
	end
end

fn_Ra = function(up)
	return function(e)
	local b, d, _, c
	_ = 1
	while true do
		if _ == 1 then
			d, _, b = up[1].value, 190, e.ChildAdded
			b, c = b.Connect, b
		elseif _ == 82 then
			b(c, d)
			return
		elseif _ == 190 then
			b(c, d)
			d, b = up[2].value, e.ChildRemoved
			_, b, c = 82, b.Connect, b
		else
			break
		end
	end
	end
end

fn_u = function(up)
	return function(e)
	local b
	b = up[1].value
	b.tpOnClose = e
	return
	end
end

fn_Ya = function(up)
	return function(i)
	local e, b, c, _, j, m, n, d, a, l, k
	_ = 159
	while true do
		if _ == 73 then
			_ = 150
			c(l, n)
		elseif _ == 97 then
			j = j(c)
			c = j
			_ = ((c and 148) or (201))
		elseif _ == 148 then
			l = 0
			_, c = 201, (j > l)
		elseif _ == 150 then
			return
		elseif _ == 159 then
			c, _, j = i, 97, tonumber
		elseif _ == 183 then
			_, e = 230, e(b)
			m, d, k = j, tostring, ": "
		elseif _ == 185 then
			_, a = 183, a(e)
			n.Title = a
			e, b = up[3].value, "minDistance"
		elseif _ == 201 then
			_ = ((c and 222) or (150))
		elseif _ == 222 then
			l, up[1].value = _G, j
			_, c = 185, l.AutoSettings
			c.MIN_DIST = j
			a, n, e, c = up[3].value, {}, "notification", up[2].value
		elseif _ == 230 then
			d = d(m)
			b = (k .. d)
			a = (e .. b)
			_, n.Content = 73, a
			a = 1.5
			n.Duration = a
			l, c = c, c.Notify
		else
			break
		end
	end
	end
end

fn_Qc = function()
	return function()
	return
	end
end

fn_Q = function(up)
	return function(i)
	local e, b, _, d, g, k, c, l, j, a
	_ = 161
	while true do
		if _ <= 30 then
			_, b = 80, b(k)
			a = (e .. b)
			g.Content = a
			a = 3
			g.Duration = a
			l, c = c, c.Notify
		elseif _ >= 31 and _ <= 58 then
			c, a, _, e, g = up[2].value, up[3].value, 143, "keybindSetTitle", {}
		elseif _ >= 59 and _ <= 109 then
			_ = 248
			c(l, g)
		elseif _ == 110 then
			c(l, g)
			_ = (((d > a) and 248) or (226))
		elseif _ >= 111 and _ <= 142 then
			_, e = (3330 / _), e(b)
			b, k = tostring, i.value
		elseif _ == 143 then
			_, a = (254 - _), a(e)
			g.Title = a
			e, b = up[3].value, "keybindSetDesc"
		elseif _ == 161 then
			d = 51
			i = {value = i}
			_, i[2] = 203, i
			c, j = fn_ce({h[1], i}), pcall
		elseif _ == 191 then
			a = a(e)
			g.Content = a
			_, a = 110, 3
			g.Duration = a
			c, l = c.Notify, c
		elseif _ == 203 then
			j = j(c)
			_ = ((j and (58)) or 226)
		elseif _ == 226 then
			_, c, g, e, a = 252, up[2].value, {}, "keybindErrorTitle", up[3].value
		elseif _ == 248 then
			return
		elseif _ == 252 then
			a = a(e)
			_, g.Title = 191, a
			e, a = "keybindErrorDesc", up[3].value
		else
			break
		end
	end
	end
end

fn_E = function()
	return function()
	local r, d, x, g, p, w, b, u, i, t, j, e, c, v, a, s, q, o, n, _, l
	o = 4
	while true do
		if o == 4 then
			a, e, r, c, u, b, v, d, g, t, q, s, w, _, l, p, j, x = "ba", "la", "ar", "al", "da", "ca", "ga", "el", "er", "an", "fa", "be", 9, "in", "le", "ka", {}, "en"
			j[1], j[2], o, j[3], j[4], j[5], j[6], j[7], j[8], j[9], j[10], j[11], j[12], j[13], j[14], j[15], j[16] = c, t, 228, r, a, s, b, u, d, x, g, q, v, _, p, e, l
			b, a, g, s, _, c, e, v, d, u, p, t, r, x, q = "ra", "ni", "ta", "on", "ve", "ma", "zo", "va", "ro", "ri", "xi", "mi", "na", "sa", "ti"
			j[17], j[18], j[19], j[20], j[21], j[22], j[23], j[24], j[25], j[26], j[27], j[28], j[29], j[30], j[31] = c, t, r, a, s, b, u, d, x, g, q, v, _, p, e
			i = j
			i = {value = i}
			j, t = fn_ae({i}), math
			t, r, c = 1, 3, t.random
		elseif o == 6 then
			s = math
			o, s, a, u, b = 212, 4, s.min, (#t), 10
			b = (b - u)
		elseif o == 28 then
			r = r(unpack(a))
			o, t = 61, r
		elseif o == 37 then
			o, s = 238, pack(s(b, u))
		elseif o >= 38 and o <= 50 then
			r = r(unpack(a))
			t = r
			o = (((n >= s) and (61)) or (o + 97))
		elseif o >= 51 and o <= 54 then
			s, r = math, j
			b, s, o, a = 5, 3, 112, s.random
		elseif o == 55 then
			b = b(unpack(u))
			a = (s .. b)
			t = (r .. a)
			o = (((w > x) and (3355 / o)) or (235))
		elseif o == 61 then
			w, r, a = 161, (#t), 10
			o = (((r > a) and 255) or 206)
		elseif o == 67 then
			a, s = (#t), 10
			o = (((a > s) and (224)) or 136)
		elseif o == 69 then
			s, b = (#t), 9
			a = (s < b)
			o = (((w < b) and (51)) or (222))
		elseif o >= 70 and o <= 84 then
			g, o, x, u, d = 10, 198, 1, t.sub, t
		elseif o >= 85 and o <= 110 then
			o, u = 55, pack(u(d, x))
		elseif o == 111 then
			o, u = (o + 42), pack(u(d, x))
		elseif o == 112 then
			o, a = (19600 / o), pack(a(s, b))
		elseif o == 116 then
			s = s(b)
			d, o, b, u = 2, 249, t.sub, t
		elseif o == 135 then
			r = r(a, s, b)
			t = r
			o = (((w >= b) and (206)) or 224)
		elseif o == 136 then
			u = 1
			d, b, o, s = u, t, 137, t.sub
		elseif o == 137 then
			s = s(b, u, d)
			o, s, b = 116, s.upper, s
		elseif o == 138 then
			a = a(s, b)
			s = 1
			r = (a == s)
			a = r
			o = ((a and 69) or 222)
		elseif o >= 139 and o <= 140 then
			r, n = 2, 26
			o = (((c == r) and (51)) or (151))
		elseif o == 145 then
			o, a = 28, pack(a(s, b))
		elseif o >= 146 and o <= 147 then
			o, a = 39, pack(a(s, b))
		elseif o >= 148 and o <= 151 then
			s, o, r = math, (o + (-4)), j
			s, b, a = 3, 6, s.random
		elseif o >= 152 and o <= 156 then
			b = b(unpack(u))
			t = (t .. b)
			u, d = (#t), 10
			o = (((u > d) and (12852 / o)) or (369 - o))
		elseif o == 157 then
			a = a(s, b, u)
			t = a
			o = (((n <= b) and 61) or (136))
		elseif o >= 158 and o <= 197 then
			o, r = 92, r(unpack(a))
			d, b, s = math, j, "_"
			u, x, d = d.random, 4, 2
		elseif o >= 198 and o <= 205 then
			u = u(d, x, g)
			o, t = (o + 18), u
		elseif o == 206 then
			n, s, o, w = 121, math, 138, 152
			s, b, a = 1, 2, s.random
		elseif o >= 207 and o <= 215 then
			o, a = (o + 7), a(s, b)
			b = math
			s, u, b = b.random, a, 1
		elseif o == 216 then
			s, a = 4, (#t)
			o = (((a < s) and 235) or (67))
		elseif o >= 217 and o <= 221 then
			s = s(b, u)
			d, b = math, tostring
			d, u, g = 0, d.random, 10
			x, g = (g ^ s), 1
			o, x = 111, (x - g)
		elseif o == 222 then
			w = 22
			o = ((a and (6)) or 216)
		elseif o == 224 then
			a, o, s, u, b = t.sub, 157, t, 10, 1
		elseif o == 228 then
			c = c(t, r)
			r, t = 1, nil
			o = (((c == r) and 229) or (140))
		elseif o == 229 then
			r, s = j, math
			a, s, o, b = s.random, 4, 145, 8
		elseif o == 235 then
			o, b, a = 37, math, tostring
			b, s, u = 0, b.random, 99
		elseif o == 238 then
			a = a(unpack(s))
			t = (t .. a)
			o = (((w > b) and 67) or 216)
		elseif o == 249 then
			b = b(u, d)
			a = (s .. b)
			return a
		elseif o == 255 then
			o, r, s, b, a = 135, t.sub, 1, 10, t
		else
			break
		end
	end
	end
end

fn_dd = function(up)
	return function()
	local a, e, m, l, i, c, k, d, j, n, g, o
	o = 158
	while true do
		if o <= 5 then
			o, n = (208 - o), "تم حفظ المكان"
		elseif o >= 6 and o <= 32 then
			return
		elseif o >= 33 and o <= 42 then
			o = ((i and (3150 / o)) or (1120 / o))
		elseif o == 43 then
			j = up[1].value
			c, i = "HumanoidRootPart", j.Character
			j, o, i = i, (212 - o), i.FindFirstChild
		elseif o >= 44 and o <= 89 then
			j(c, l)
			o = (((k < n) and (445 / o)) or (32))
		elseif o == 90 then
			k, j = 204, i.CFrame
			up[2].value, o, a, l, j, n = j, 213, "notification", {}, up[4].value, up[3].value
		elseif o >= 91 and o <= 140 then
			n = "Position saved"
			o = (((m <= g) and (5)) or (374 - o))
		elseif o == 158 then
			j, k, m, g, d = up[1].value, 156, 218, 121, 251
			i = j.Character
			o = ((i and (43)) or (35))
		elseif o == 169 then
			i = i(j, c)
			o = (((k >= d) and (234)) or (204 - o))
		elseif o >= 170 and o <= 203 then
			o = ((n and (234)) or (140))
		elseif o >= 204 and o <= 213 then
			n = n(a)
			l.Title = n
			e = _G
			a, e = e.SelectedLanguage, "Arabic"
			n = (a == e)
			o = ((n and (5)) or (43239 / o))
		elseif o >= 214 then
			l.Content = n
			n = 2
			l.Duration = n
			o, c, j = 89, j, j.Notify
		else
			break
		end
	end
	end
end

fn_Hc = function(up)
	return function()
	local e, _, b
	_ = 191
	while true do
		if _ == 46 then
			e(b)
			return
		elseif _ == 191 then
			b = task
			b, _, e = fn_if_({a[1], a[2], a[4], a[3]}), 46, b.spawn
		else
			break
		end
	end
	end
end

fn_Vb = function(up)
	return function(i)
	local c, d, j, _, a, e
	_ = 239
	while true do
		if _ == 2 then
			j = j(c)
			c = j
			_ = ((c and (97)) or 163)
		elseif _ == 97 then
			_, d = 163, 0
			c = (j > d)
		elseif _ == 163 then
			e, a = 229, 86
			_ = ((c and (210)) or (250))
		elseif _ >= 164 and _ <= 210 then
			c = up[1].value
			c.gJump = j
			_ = (((a >= e) and (239)) or (460 - _))
		elseif _ == 239 then
			_, c, j = 2, i, tonumber
		elseif _ >= 240 then
			return
		else
			break
		end
	end
	end
end

fn_pc = function(up)
	return function(i)
	local g, n, d, o, j, a, l, b, c, e, k, m
	o = 98
	while true do
		if o <= 17 then
			n, a, o, up[1].value, e, c = {}, up[3].value, (o + 131), j, "notification", up[2].value
		elseif o == 18 then
			o, l = 237, 0
			c = (j > l)
		elseif o == 98 then
			o, j, c = 217, tonumber, i
		elseif o == 136 then
			d = d(m)
			b = (k .. d)
			a = (e .. b)
			o, n.Content = 142, a
			a = 1.5
			n.Duration = a
			l, c = c, c.Notify
		elseif o >= 137 and o <= 142 then
			c(l, n)
			o = (((g <= a) and (237)) or (189))
		elseif o >= 143 and o <= 148 then
			o, a = (o + 24), a(e)
			n.Title = a
			b, e = "autoHoldDistance", up[3].value
		elseif o >= 149 and o <= 172 then
			o, e = 136, e(b)
			d, m, k = tostring, j, ": "
		elseif o == 189 then
			return
		elseif o == 217 then
			j = j(c)
			c = j
			o = ((c and 18) or 237)
		elseif o == 237 then
			g = 202
			o = ((c and (17)) or 189)
		else
			break
		end
	end
	end
end

fn_ic = function(up)
	return function(i)
	local a, c, b, d, _, g
	_ = 71
	while true do
		if _ <= 17 then
			return
		elseif _ >= 18 and _ <= 70 then
			g = g(a)
			d.Content = g
			g = 5
			d.Duration = g
			_, b, c = 131, b.Notify, b
		elseif _ == 71 then
			up[1].value = i
			_ = ((i and (124)) or (17))
		elseif _ >= 72 and _ <= 124 then
			b, d, g, _, a = up[2].value, {}, up[3].value, 127, "autoHoldWarnTitle"
		elseif _ >= 125 and _ <= 127 then
			_, g = 65, g(a)
			d.Title = g
			g, a = up[3].value, "autoHoldWarnDesc"
		elseif _ >= 128 then
			_ = (_ + (-114))
			b(c, d)
		else
			break
		end
	end
	end
end

fn_Yc = function(up)
	return function()
	local j, _, d, c, i, a, e, g
	_ = 64
	while true do
		if _ == 19 then
			i(j, c)
			_, j = 232, task
			i, j = j.wait, 1
		elseif _ >= 20 and _ <= 52 then
			i(j)
			_, i = 228, createMainScript
		elseif _ == 53 then
			i()
			j = task
			_, j, i = 22, 1, j.wait
		elseif _ >= 54 and _ <= 56 then
			_, i = 138, up[4].value
			j, i = i, i.Destroy
		elseif _ == 63 then
			i, j = _G, "English"
			i.SelectedLanguage = j
			_ = (((a > e) and (92)) or (56))
		elseif _ == 64 then
			d, _, c, e, g, i, a = up[2].value, 188, {}, 240, "notification", up[1].value, 138
		elseif _ == 75 then
			d = d(g)
			c.Content = d
			_, d = 19, 3
			c.Duration = d
			j, i = i, i.Notify
		elseif _ >= 76 and _ <= 137 then
			_, j, i = (148 - _), "Arabic", _G
			i.SelectedLanguage = j
		elseif _ == 138 then
			_ = (7314 / _)
			i(j)
			i = up[3].value
		elseif _ == 188 then
			d = d(g)
			c.Title = d
			_, g, d = 75, "languageChanged", up[2].value
		elseif _ >= 189 and _ <= 228 then
			i()
			return
		elseif _ == 232 then
			i(j)
			j = _G
			i, j = j.SelectedLanguage, "Arabic"
			_ = (((i == j) and 63) or (92))
		else
			break
		end
	end
	end
end

fn_yd = function(up)
	return function(e)
	local b, _, d, c
	_ = 125
	while true do
		if _ <= 99 then
			return
		elseif _ == 100 then
			b = b(c)
			c = b
			_ = ((c and (211)) or (172))
		elseif _ == 125 then
			c, _, b = e, 100, tonumber
		elseif _ == 172 then
			_ = ((c and (_ + 22)) or (70))
		elseif _ >= 173 and _ <= 194 then
			_, c = (264 - _), up[1].value
			c.gSpeed = b
		elseif _ >= 195 then
			d = 0
			_, c = (383 - _), (b > d)
		else
			break
		end
	end
	end
end

fn_V = function(up)
	return function(i)
	local j, l, c, e, g, a, b, _
	_ = 6
	while true do
		if _ <= 3 then
			_ = ((e and (243)) or (68 - _))
		elseif _ == 6 then
			l = _G
			l, c = "Arabic", l.SelectedLanguage
			j = (c == l)
			_ = ((j and (140)) or (86))
		elseif _ >= 40 and _ <= 64 then
			b = a.Name
			e = (b == i)
			_ = ((e and (196)) or (120 / _))
		elseif _ == 65 then
			g, a = j(c, l)
			l = g
			_ = (((l == nil) and (114)) or (40))
		elseif _ >= 66 and _ <= 86 then
			_ = ((j and (17372 / _)) or (7740 / _))
		elseif _ >= 87 and _ <= 113 then
			_, j = 202, "Everyone"
		elseif _ == 114 then
			j = nil
			return j
		elseif _ >= 115 and _ <= 134 then
			j = nil
			return j
		elseif _ >= 135 and _ <= 140 then
			_, j = 86, "الكل"
		elseif _ >= 141 and _ <= 173 then
			l, j = game, pairs
			c = l.Players
			_, c, l = 229, c.GetPlayers, c
		elseif _ >= 174 and _ <= 188 then
			j, c, l = j(unpack(c))
			j, c, l = iter(j, c, l)
			g, a = j(c, l)
			l = g
			_ = (((l == nil) and (21432 / _)) or (40))
		elseif _ >= 189 and _ <= 196 then
			_, b = (588 / _), up[1].value
			e = (a ~= b)
		elseif _ >= 197 and _ <= 202 then
			_ = (((i == j) and (336 - _)) or (173))
		elseif _ >= 203 and _ <= 229 then
			_, c = 188, pack(c(l))
		elseif _ >= 230 then
			return a
		else
			break
		end
	end
	end
end

fn_ab = function(up)
	return function(i, j, c)
	local l, p, e, q, a, k, m, g, d, n, b, o
	o = 197
	while true do
		if o <= 6 then
			k = k(d, m, g)
			o, b = (o + 58), (not k)
		elseif o == 7 then
			o = ((l and (o + 241)) or (196))
		elseif o >= 8 and o <= 34 then
			o = (((l > p) and (131 - o)) or (62))
		elseif o >= 35 and o <= 57 then
			p = i.Slots
			l = (not p)
			o = (((q >= n) and (53 - o)) or (197))
		elseif o == 58 then
			o = ((b and (217)) or (244))
		elseif o >= 59 and o <= 65 then
			o = (((a <= 0) and (o + 133)) or (281 - o))
		elseif o >= 66 and o <= 70 then
			o, b = (o + 174), b(k, d)
		elseif o == 71 then
			o = (((l ~= c) and (o + 77)) or (315 - o))
		elseif o >= 72 and o <= 90 then
			o = ((b and (o + 26)) or (240))
		elseif o >= 91 and o <= 97 then
			l = nil
			return l
		elseif o >= 98 and o <= 115 then
			o = (((a <= 0) and (167)) or (71))
		elseif o == 116 then
			d, b = "Player", e.Data
			o, b, k = 66, b.FindFirstChild, b
		elseif o >= 117 and o <= 138 then
			b = b(k, d)
			o = (((q <= n) and (285 - o)) or (90))
		elseif o >= 139 and o <= 147 then
			p, l = 4, 1
			a = l
			o = (((p ~= p) and (97)) or (236))
		elseif o == 148 then
			n, q, o, b = 187, 222, (401 - o), i.Slots
			k, e, d = tostring, b[j], l
		elseif o >= 149 and o <= 150 then
			o = (((l > p) and (97)) or (o + 32))
		elseif o >= 151 and o <= 166 then
			d, o, b, k = "Data", 137, e.FindFirstChild, e
		elseif o == 167 then
			o = (((l < p) and (16199 / o)) or (o + (-96)))
		elseif o >= 168 and o <= 181 then
			e = e(b, unpack(k))
			b = e
			o = ((b and (o + (-11))) or (90))
		elseif o == 182 then
			o = (((a ~= a) and (167)) or (20384 / o))
		elseif o >= 183 and o <= 194 then
			m = e.Data
			d = m.Player
			d, k = nil, d.Value
			b = (k == d)
			o = ((b and (38745 / o)) or (58))
		elseif o == 195 then
			o = (((l < p) and (97)) or (219))
		elseif o == 196 then
			e, p = j, i.Slots
			o, a, p = 251, p, p.FindFirstChild
		elseif o == 197 then
			l, n, q = (not i), 7, 145
			o = ((l and (7)) or (46))
		elseif o >= 198 and o <= 216 then
			g, k, d, o, m = l, up[1].value, i, (o + (-205)), j
		elseif o == 217 then
			return l
		elseif o >= 218 and o <= 235 then
			o = (((a ~= a) and (o + (-122))) or (15549 / o))
		elseif o == 236 then
			o = (((a > 0) and (35400 / o)) or (182))
		elseif o >= 237 and o <= 240 then
			o = ((b and (o + (-51))) or (244))
		elseif o >= 241 and o <= 244 then
			l = (l + a)
			o = (((a > 0) and (34)) or (o + (-182)))
		elseif o >= 245 and o <= 248 then
			o = ((l and (255)) or (34472 / o))
		elseif o >= 249 and o <= 251 then
			o, p = 248, p(a, e)
			l = (not p)
		elseif o >= 252 and o <= 253 then
			o, k = 169, pack(k(d))
			e, b = e.FindFirstChild, e
		elseif o >= 254 then
			l = nil
			return l
		else
			break
		end
	end
	end
end

fn_od = function(up)
	return function()
	local j, d, b, i, c, e, _, g
	_ = 48
	while true do
		if _ <= 3 then
			_ = ((j and (129)) or (190 - _))
		elseif _ >= 4 and _ <= 40 then
			_, j = (720 / _), j(c, d)
		elseif _ == 41 then
			j = false
			return j
		elseif _ == 48 then
			c, i = "PlayerGui", up[1].value
			j, _, i = i, 94, i.FindFirstChild
		elseif _ == 90 then
			b, e = 200, 238
			_ = ((j and 93) or (3))
		elseif _ == 93 then
			j, d = i.TBDUI, "Main"
			_, j, c = 207, j.FindFirstChild, j
		elseif _ == 94 then
			i = i(j, c)
			j = i
			_ = ((j and (198)) or 90)
		elseif _ >= 95 and _ <= 128 then
			_, j = (_ + 65), j(c, d)
		elseif _ == 129 then
			c = i.TBDUI
			d, _, j = "Scorebar", (_ + (-7)), c.Main
			j, c = j.FindFirstChild, j
		elseif _ >= 130 and _ <= 152 then
			g = i.TBDUI
			d = g.Main
			c = d.Scorebar
			j = c.Visible
			return j
		elseif _ >= 153 and _ <= 187 then
			_ = ((j and (152)) or (41))
		elseif _ >= 188 and _ <= 198 then
			d, _, j, c = "TBDUI", (_ + (-190)), i.FindFirstChild, i
		elseif _ == 207 then
			j = j(c, d)
			_ = (((e >= b) and (3)) or 41)
		else
			break
		end
	end
	end
end

fn_ya = function(up)
	return function(K)
	local j, q, c, E, n, d, l, A, I, C, H, L, u, x, _, y, r, t, s, J, G, w, k, p, m, i, D, a, N, v, F, e, b, M, f, g, B
	N = 47
	while true do
		if N <= 1 then
			N = ((k and (95 - N)) or (N + 161))
		elseif N == 2 then
			N = ((A and (155)) or (226))
		elseif N == 3 then
			d = "أي ساحة"
			N = (((v <= u) and (70)) or (213))
		elseif N >= 4 and N <= 8 then
			x, C = 12, 80
			N = (((k == w) and (196)) or (N + 116))
		elseif N >= 9 and N <= 11 then
			A, N, M, d = s.FindFirstChild, 12, s, "Slots"
		elseif N == 12 then
			A = A(M, d)
			N = ((A and (233)) or (177))
		elseif N >= 13 and N <= 14 then
			M, d = s.Name, up[1].value
			A = (M ~= d)
			N = (((n <= c) and (101)) or (175 - N))
		elseif N == 15 then
			L, I = A(M, d)
			d = L
			N = (((d == nil) and (177)) or (3705 / N))
		elseif N == 16 then
			E, t, r = E(unpack(t))
			E, t, r = iter(E, t, r)
			y, s = E(t, r)
			r = y
			N = (((r == nil) and (128)) or (235))
		elseif N >= 17 and N <= 27 then
			N = (((q < H) and (315 / N)) or (130))
		elseif N >= 28 and N <= 36 then
			N = ((J and (N + 9)) or (N + 224))
		elseif N == 37 then
			m, D, w, N, k = q, I, s, 86, up[6].value
		elseif N == 38 then
			N = (((_ > 0) and (102)) or (N + 2))
		elseif N == 39 then
			A, M, d = A(M)
			A, M, d = iter(A, M, d)
			L, I = A(M, d)
			d = L
			N = (((d == nil) and (177)) or (N + 208))
		elseif N == 40 then
			N = (((_ ~= _) and (840 / N)) or (N + 164))
		elseif N >= 41 and N <= 43 then
			N = ((E and (6880 / N)) or (N + 211))
		elseif N == 47 then
			E, b, f = workspace, 189, 0
			j = E.Arenas
			N = ((j and (109)) or (254))
		elseif N >= 48 and N <= 50 then
			N = ((w and (185)) or (N + 118))
		elseif N >= 51 and N <= 53 then
			N = (((q > H) and (765 / N)) or (4845 / N))
		elseif N == 54 then
			A = A(M)
			N = ((A and (231 - N)) or (N + 94))
		elseif N >= 55 and N <= 60 then
			A, c, n = (M ~= d), 81, 148
			N = ((A and (72 - N)) or (219 - N))
		elseif N == 61 then
			N = (((q < H) and (N + (-46))) or (N + 180))
		elseif N >= 62 and N <= 68 then
			k = p.Data
			J = k.Player
			e = J.Value
			J = e
			N = ((J and (315 - N)) or (188))
		elseif N == 69 then
			N = ((e and (245 - N)) or (262 - N))
		elseif N == 70 then
			N = ((d and (58)) or (90))
		elseif N >= 71 and N <= 76 then
			k = k(w, D, m)
			N = ((k and (222)) or (17612 / N))
		elseif N == 77 then
			k = nil
			N = (((K == k) and (234)) or (213))
		elseif N >= 78 and N <= 80 then
			e = e(J, k)
			N = (((i <= F) and (14160 / N)) or (193))
		elseif N >= 81 and N <= 85 then
			D, w, m, k = q, I, e, s
			return k, w, D, m
		elseif N >= 86 and N <= 88 then
			k = k(w, D, m)
			J = (not k)
			N = (((l > G) and (252)) or (130))
		elseif N == 89 then
			N, e, k, J = 131, p.FindFirstChild, "Data", p
		elseif N >= 90 and N <= 91 then
			d = "Any Arena"
			N = (((n <= c) and (58)) or (193))
		elseif N == 92 then
			N, t, r = (N + (-49)), (#j), 0
			E = (t > r)
		elseif N >= 93 and N <= 94 then
			w, D, a, C, m, N, x = up[5].value, s, nil, 95, k, 122, 98
		elseif N >= 95 and N <= 100 then
			N = (((_ <= 0) and (61)) or (N + 146))
		elseif N == 101 then
			N, m, w, D, k = (175 - N), q, s, I, up[5].value
		elseif N >= 102 and N <= 103 then
			N = (((q > H) and (15)) or (4080 / N))
		elseif N == 104 then
			q = q(H, _)
			N = ((q and (169)) or (1560 / N))
		elseif N >= 105 and N <= 108 then
			N, w = 250, "عدوى"
		elseif N == 109 then
			u, E, v = 101, {}, 4
			E, r, j = pairs, workspace, E
			t = r.Arenas
			r, N, t = t, 168, t.GetChildren
		elseif N >= 110 and N <= 113 then
			w = "Infection"
			N = (((x <= C) and (N + 32)) or (8))
		elseif N == 114 then
			N = 240
			k(w, D)
		elseif N >= 115 and N <= 122 then
			w = w(D, m, a)
			N = ((w and (145)) or (238))
		elseif N >= 123 and N <= 124 then
			m, k = _G, up[3].value
			m, D = "Arabic", m.SelectedLanguage
			w = (D == m)
			N = ((w and (165)) or (N + (-75)))
		elseif N >= 125 and N <= 127 then
			N, J = (154 - N), e.Parent
		elseif N == 128 then
			t = nil
			E = (K == t)
			N = ((E and (11776 / N)) or (171 - N))
		elseif N >= 129 and N <= 130 then
			e = s.Slots
			N, J, k, p = (N + 11), tostring, q, e[I]
		elseif N >= 131 and N <= 133 then
			e = e(J, k)
			N = (((n >= c) and (43)) or (69))
		elseif N == 134 then
			N, k = 1, "Right"
		elseif N >= 135 and N <= 141 then
			J = pack(J(k))
			N, p, e = 154, p.FindFirstChild, p
		elseif N >= 142 and N <= 147 then
			J = true
			N = (((x >= C) and (34510 / N)) or (34800 / N))
		elseif N == 148 then
			I, A, q, L = "Left", pairs, "Right", {}
			N, L[1], L[2] = (187 - N), I, q
			M = L
		elseif N >= 149 and N <= 154 then
			p = p(e, unpack(J))
			e = p
			N = ((e and (89)) or (N + (-85)))
		elseif N == 155 then
			A = nil
			N = (((K == A) and (N + 22)) or (35030 / N))
		elseif N >= 156 and N <= 160 then
			E = j[1]
			t, r, y, s = E.arena, E.side, E.slot, E.player
			return t, r, y, s
		elseif N == 161 then
			N = ((A and (28497 / N)) or (N + (-152)))
		elseif N >= 162 and N <= 164 then
			k = "Left"
			N = (((x > C) and (94)) or (213))
		elseif N >= 165 and N <= 166 then
			w = "فريق"
			N = (((x <= C) and (49)) or (89))
		elseif N == 167 then
			N, w = 185, "Team"
		elseif N == 168 then
			N, t = (184 - N), pack(t(r))
		elseif N == 169 then
			q, H = 1, 4
			_ = q
			N = (((H ~= H) and (15)) or (38))
		elseif N >= 170 and N <= 173 then
			k, m, J = up[3].value, _G, false
			m, D = "Arabic", m.SelectedLanguage
			w = (D == m)
			N = ((w and (108)) or (250))
		elseif N >= 174 and N <= 176 then
			k, e = "Player", p.Data
			J, N, e = e, 80, e.FindFirstChild
		elseif N == 177 then
			y, s = E(t, r)
			r = y
			N = (((r == nil) and (128)) or (N + 58))
		elseif N >= 178 and N <= 187 then
			N = (((k == w) and (18685 / N)) or (238))
		elseif N == 188 then
			N = ((J and (314 - N)) or (N + (-160)))
		elseif N >= 189 and N <= 193 then
			N = ((e and (N + (-127))) or (240))
		elseif N >= 194 and N <= 196 then
			x, C, w = 221, 116, "Left"
			k = (I == w)
			N = ((k and (134)) or (1))
		elseif N >= 197 and N <= 207 then
			N = (((_ <= 0) and (21)) or (130))
		elseif N == 208 then
			M, d = s.Name, "Arena5ICED"
			A = (M == d)
			N = (((f <= b) and (210 - N)) or (416 - N))
		elseif N >= 209 and N <= 213 then
			N = (((e == K) and (N + (-132))) or (453 - N))
		elseif N >= 214 and N <= 222 then
			N, J = (52836 / N), true
		elseif N >= 223 and N <= 226 then
			G, M, l, g, B, I = 85, up[1].value, 122, 149, 158, _G
			L, I = I.SelectedLanguage, "Arabic"
			d = (L == I)
			N = ((d and (3)) or (15820 / N))
		elseif N >= 227 and N <= 233 then
			F, N, c, n, M, A, i = 73, (287 - N), 233, 51, s, up[2].value, 87
		elseif N == 234 then
			w = table
			N, D, w, k = 114, {}, j, w.insert
			D.arena = s
			D.side = I
			D.slot = q
			D.player = e
		elseif N == 235 then
			n, M, c, d = 161, s.Name, 203, "Arena5"
			A = (M == d)
			N = ((A and (2)) or (N + (-27)))
		elseif N >= 236 and N <= 238 then
			N = ((J and (77)) or (240))
		elseif N >= 239 and N <= 240 then
			q = (q + _)
			N = (((_ > 0) and (12240 / N)) or (95))
		elseif N == 241 then
			N = (((_ ~= _) and (15)) or (130))
		elseif N >= 242 and N <= 247 then
			_, q = I, s.Slots
			N, H, q = (351 - N), q, q.FindFirstChild
		elseif N >= 248 and N <= 249 then
			k = up[4].value
			J = (e ~= k)
			N = (((B <= g) and (160)) or (437 - N))
		elseif N >= 250 and N <= 251 then
			x, C = 159, 10
			N = ((w and (8)) or (28250 / N))
		elseif N == 252 then
			N = ((J and (43596 / N)) or (60480 / N))
		elseif N >= 253 then
			j = nil
			return j
		else
			break
		end
	end
	end
end

fn_ea = function(up)
	return function(i, j, c, l)
	local n, m, e, b, a, g, k, o
	o = 209
	while true do
		if o <= 1 then
			a, e = a(e, b)
			b = a
			o = ((b and (119 - o)) or (57))
		elseif o == 27 then
			o, b = 242, e
		elseif o == 52 then
			o = ((e and (237 - o)) or (201 - o))
		elseif o == 56 then
			a, e = a(e, b)
			b = a
			o = ((b and 27) or 242)
		elseif o == 57 then
			o = ((b and (104)) or (76))
		elseif o >= 58 and o <= 76 then
			a, e = nil, nil
			return a, e
		elseif o == 91 then
			return a, e
		elseif o >= 92 and o <= 104 then
			return a, e
		elseif o == 114 then
			m, g = 159, 118
			o = ((e and (175)) or 171)
		elseif o == 118 then
			o, b = 57, e
		elseif o == 133 then
			o, a = 203, "Right"
		elseif o >= 134 and o <= 149 then
			o, e = 185, "Team"
		elseif o == 171 then
			e = "Infection"
			o = (((m >= g) and 175) or (104))
		elseif o == 172 then
			o, a = 223, "Left"
		elseif o == 175 then
			g, m = 149, 155
			o = (((a == e) and 215) or (188))
		elseif o >= 176 and o <= 179 then
			o, e = 114, "عدوى"
		elseif o >= 180 and o <= 185 then
			o = (((a == e) and (383 - o)) or (76))
		elseif o == 186 then
			n = n(a)
			o = ((n and (197)) or 216)
		elseif o >= 187 and o <= 188 then
			a, k = up[2].value, _G
			k, b = "Arabic", k.SelectedLanguage
			e = (b == k)
			o = ((e and (39480 / o)) or (52))
		elseif o >= 189 and o <= 197 then
			a, n = nil, nil
			return n, a
		elseif o == 198 then
			e, o, b, a = i, (198 / o), j, up[3].value
		elseif o == 203 then
			o = ((a and 223) or (172))
		elseif o == 209 then
			a, o, n = i, 186, up[1].value
		elseif o == 210 then
			e = "فريق"
			o = (((m >= g) and (52)) or (197))
		elseif o == 215 then
			e = "Left"
			a = (j == e)
			o = ((a and 133) or (203))
		elseif o == 216 then
			n, k, a = j, _G, up[2].value
			b, k = k.SelectedLanguage, "Arabic"
			e = (b == k)
			o = ((e and (179)) or 114)
		elseif o == 223 then
			a, o, e, n = up[3].value, 56, i, a
			b = n
		elseif o == 242 then
			o = ((b and 91) or (76))
		else
			break
		end
	end
	end
end

fn_Eb = function(up)
	return function()
	local d, b, c, g, e, _
	_ = 18
	while true do
		if _ == 18 then
			g, d, e = 100, 53, up[1].value
			_ = ((e and (176)) or (190))
		elseif _ >= 19 and _ <= 29 then
			e(b)
			_ = (((d > g) and (18)) or (219 - _))
		elseif _ >= 30 and _ <= 124 then
			e = e(b, c)
			up[1].value = e
			return
		elseif _ >= 125 and _ <= 176 then
			_, e = 29, up[1].value
			e, b = e.Disconnect, e
		elseif _ >= 177 then
			_, b = (_ + (-66)), up[9].value
			e, c = b.Heartbeat, fn_Be({h[4], h[8], h[3], h[5], h[7], h[6], h[2], h[10]})
			e, b = e.Connect, e
		else
			break
		end
	end
	end
end

fn_pb = function(up)
	return function(e)
	local b, d, g, _
	_ = 240
	while true do
		if _ <= 238 then
			return
		elseif _ == 239 then
			b = nil
			up[2].value = b
			_ = (((d > g) and (239)) or (27))
		elseif _ == 240 then
			d, g, b, up[1].value = 121, 247, (not e), e
			_ = ((b and (239)) or (27))
		else
			break
		end
	end
	end
end

fn_gb = function(up)
	return function(e)
	local _, b, c
	_ = 123
	while true do
		if _ <= 27 then
			return
		elseif _ >= 28 and _ <= 122 then
			_, b = 217, up[3].value
		elseif _ == 123 then
			b, _, up[1].value = up[2].value, 148, e
		elseif _ == 148 then
			b()
			c = up[4].value
			b = c[1]
			_ = (((e ~= b) and (78)) or (27))
		elseif _ >= 149 then
			_ = 27
			b()
		else
			break
		end
	end
	end
end

fn_vc = function(up)
	return function(e)
	up[1].value = e
	return
	end
end

fn_bc = function(up)
	return function(i)
	local j, l, a, c, p, q, e, k, o, m, g, n, b
	o = 221
	while true do
		if o <= 24 then
			o, l = 231, pack(l(p))
		elseif o >= 25 and o <= 40 then
			b = e.Character
			o = (((m >= g) and (8382 / o)) or (158))
		elseif o >= 41 and o <= 45 then
			c.HBS, q, n = l, 170, 141
			c = up[6].value
			o = ((c and (51)) or (240 - o))
		elseif o == 46 then
			c, l = ipairs, up[3].value
			p, o, l = l, (o + (-22)), l.GetPlayers
		elseif o >= 47 and o <= 52 then
			l, p = up[1].value, 0
			o, c = 199, (l > p)
		elseif o == 53 then
			c = c(l, p, a)
			c, up[1].value, p = up[2].value, c, up[4].value
			a = up[1].value
			l = p[a]
			o = ((l and (41)) or (62))
		elseif o >= 54 and o <= 62 then
			o, l = 41, 1
		elseif o >= 63 and o <= 96 then
			return
		elseif o == 119 then
			j = j(c)
			o = ((j and 154) or 140)
		elseif o == 140 then
			o, j = 154, 0
		elseif o == 154 then
			l = math
			c, o, p = l.clamp, 180, l
			p, l = j, p.floor
		elseif o >= 155 and o <= 179 then
			k, o, b = e.Character, 230, up[7].value
		elseif o == 180 then
			o, l = 53, l(p)
			a, p = 10, 0
		elseif o >= 181 and o <= 199 then
			g, m = 160, 225
			o = ((c and (o + (-153))) or (19104 / o))
		elseif o >= 200 and o <= 204 then
			a, e = c(l, p)
			p = a
			o = (((p == nil) and (96)) or (o + 46))
		elseif o == 221 then
			o, j, c = 119, tonumber, i
		elseif o >= 222 and o <= 230 then
			b(k)
			o = (((q < n) and (271 - o)) or (204))
		elseif o == 231 then
			c, l, p = c(unpack(l))
			c, l, p = iter(c, l, p)
			a, e = c(l, p)
			p = a
			o = (((p == nil) and (o + (-135))) or (o + 19))
		elseif o >= 232 and o <= 250 then
			k = up[5].value
			b = (e ~= k)
			o = ((b and (33)) or (254))
		elseif o >= 251 then
			o = ((b and (40132 / o)) or (204))
		else
			break
		end
	end
	end
end

fn_kb = function(up)
	return function(i)
	local g, j, l, a, _, e, k, c
	_ = 133
	while true do
		if _ <= 13 then
			_ = ((g and (153)) or (_ + 121))
		elseif _ == 14 then
			j()
			l, j, e = {}, up[4].value, _G
			e, a = "Arabic", e.SelectedLanguage
			g = (a == e)
			_ = ((g and (77)) or (3178 / _))
		elseif _ >= 15 and _ <= 20 then
			_, g = 183, "Anti-fire disabled"
		elseif _ >= 21 and _ <= 30 then
			return
		elseif _ >= 31 and _ <= 60 then
			_, k, j = (230 - _), 230, up[2].value
		elseif _ >= 61 and _ <= 81 then
			_, g = (304 - _), "تم إيقاف مضاد النار"
		elseif _ == 82 then
			_, g = (1066 / _), "تم تفعيل مضاد النار"
		elseif _ >= 83 and _ <= 103 then
			j(c, l)
			_ = (((k < g) and (77)) or (133 - _))
		elseif _ >= 104 and _ <= 112 then
			j(c, l)
			_ = (((k < g) and (_ + 115)) or (30))
		elseif _ == 133 then
			k, up[1].value = 14, i
			_ = ((i and (60)) or (220))
		elseif _ >= 134 and _ <= 152 then
			_, g = 153, "Anti-fire enabled"
		elseif _ == 153 then
			l.Title = g
			_, g = 103, ""
			l.Content = g
			g = 3
			l.Duration = g
			c, j = j, j.Notify
		elseif _ >= 154 and _ <= 170 then
			j()
			e, l, j = _G, {}, up[4].value
			a, e = e.SelectedLanguage, "Arabic"
			g = (a == e)
			_ = ((g and (82)) or (13))
		elseif _ >= 171 and _ <= 219 then
			l.Title = g
			_, g = 112, ""
			l.Content = g
			g = 3
			l.Duration = g
			c, j = j, j.Notify
		elseif _ == 220 then
			_, j = (234 - _), false
			j, up[1].value = up[3].value, j
		elseif _ >= 221 then
			_ = ((g and (183)) or (247 - _))
		else
			break
		end
	end
	end
end

fn__d = function(up)
	return function(e)
	local c, _, g, b
	_ = 244
	while true do
		if _ <= 21 then
			up[1].value = b
			return
		elseif _ >= 22 and _ <= 59 then
			g = 104
			_ = ((b and (73 - _)) or (60))
		elseif _ == 60 then
			b = 3
			_ = (((g <= b) and (112 - _)) or (21))
		elseif _ == 244 then
			c, g = "4v4", 200
			b = (e == c)
			_ = ((b and (250)) or (52))
		elseif _ >= 245 then
			b = 4
			_ = (((g <= b) and (_ + (-190))) or (52))
		else
			break
		end
	end
	end
end

fn_Kc = function(up)
	return function(e)
	local c, b, _
	_ = 205
	while true do
		if _ <= 80 then
			c = up[1].value
			_, b = 244, (e == c)
		elseif _ >= 81 and _ <= 129 then
			b = nil
			b, up[1].value = nil, b
			_, up[2].value = 130, b
		elseif _ >= 130 and _ <= 204 then
			return
		elseif _ == 205 then
			b = up[1].value
			_ = ((b and (80)) or (244))
		elseif _ >= 206 then
			_ = ((b and (91)) or (130))
		else
			break
		end
	end
	end
end

fn_Kd = function(up)
	return function()
	local _, c
	_ = 63
	while true do
		if _ == 63 then
			_, c = 163, up[1].value
		elseif _ == 163 then
			c()
			return
		else
			break
		end
	end
	end
end

fn_qd = function(up)
	return function(i)
	local b, c, g, l, e, d, n, m, a, j, o, k
	o = 123
	while true do
		if o == 20 then
			o, a = 56, a(e)
			n.Title = a
			e, b = up[3].value, "strafeDistance"
		elseif o == 53 then
			g = 55
			o = ((c and 166) or (132))
		elseif o == 56 then
			e = e(b)
			m, d, o, k = j, tostring, 163, ": "
		elseif o >= 57 and o <= 76 then
			l = 0
			c = (j > l)
			o = (((g >= l) and (53)) or (166))
		elseif o == 123 then
			j, o, c, g = tonumber, 164, i, 82
		elseif o >= 124 and o <= 132 then
			return
		elseif o == 163 then
			d = d(m)
			b = (k .. d)
			a = (e .. b)
			o, n.Content = 204, a
			a = 1.5
			n.Duration = a
			c, l = c.Notify, c
		elseif o == 164 then
			j = j(c)
			c = j
			o = ((c and (76)) or 53)
		elseif o == 166 then
			up[1].value, l = j, _G
			c = l.AutoSettings
			o, c.STRAFE_DISTANCE = 20, j
			e, c, n, a = "notification", up[2].value, {}, up[3].value
		elseif o == 204 then
			c(l, n)
			o = (((g > a) and (132)) or 53)
		else
			break
		end
	end
	end
end

fn_Ma = function(up)
	return function()
	local e, _, b
	_ = 53
	while true do
		if _ == 53 then
			_, e = 115, up[1].value
			b, e = e, e.Toggle
		elseif _ == 115 then
			e(b)
			return
		else
			break
		end
	end
	end
end

fn_Sc = function()
	return function(i, j)
	local q, l, u, e, v, b, d, g, w, r, t, _, x, c, s, p, a, n, o
	o = 83
	while true do
		if o == 1 then
			b = b(u, d, x, g)
			u, x, p = workspace, i.Position, i.CFrame
			e, _ = i.CFrame, p.LookVector
			p = e.RightVector
			v = (_ + p)
			v, q = 2.5, v.Unit
			q, d, o, g, u = c, u, 43, (q * v), u.Raycast
		elseif o == 10 then
			s = s(b, u, d, x)
			v, d, b = i.CFrame, i.Position, workspace
			o, q = 1, v.RightVector
			g, q = (-q), 2.4
			u, g, b, x = b, c, b.Raycast, (g * q)
		elseif o == 23 then
			d = pack(d(x, g, q, v))
			r[1], r[2], r[3], r[4] = a, s, b, u
			setlist(r, 5, unpack(d))
			r, t = ipairs, r
			o, a = 174, t
		elseif o == 43 then
			u = u(d, x, g, q)
			e, g, d = i.CFrame, i.Position, workspace
			l, o, p = i.CFrame, 23, e.LookVector
			e = l.RightVector
			_ = (p - e)
			_, v = 2.5, _.Unit
			d, v, q, x = d.Raycast, c, (v * _), d
		elseif o >= 44 and o <= 49 then
			w, n = 214, 49
			o = ((d and (o + 30)) or (56))
		elseif o >= 50 and o <= 51 then
			x, d = u.Normal, true
			return d, x
		elseif o >= 52 and o <= 78 then
			o = ((d and (51)) or (o + 99))
		elseif o == 79 then
			x = u.Instance
			d = x.CanCollide
			o = (((w <= n) and (175 - o)) or (56))
		elseif o == 83 then
			t = RaycastParams
			o, c = 85, t.new
		elseif o == 85 then
			c = c()
			a = Enum
			r = a.RaycastFilterType
			t = r.Exclude
			c.FilterType = t
			a, r = j, {}
			r[1] = a
			t = r
			c.FilterDescendantsInstances = t
			r, b, a, x = {}, i.Position, workspace, i.CFrame
			o, x, d = 108, 2.8, x.LookVector
			u, s, d, a = (d * x), a, c, a.Raycast
		elseif o == 96 then
			d = u
			o = ((d and (o + 100)) or (49))
		elseif o == 108 then
			a = a(s, b, u, d)
			g, u, s = i.CFrame, i.Position, workspace
			g, x = 2.4, g.RightVector
			x, s, d, o, b = c, s.Raycast, (x * g), 10, s
		elseif o >= 155 and o <= 173 then
			b, u = r(a, s)
			s = b
			o = (((s == nil) and (251)) or (96))
		elseif o == 174 then
			r, a, s = r(a)
			r, a, s = iter(r, a, s)
			b, u = r(a, s)
			s = b
			o = (((s == nil) and 251) or (96))
		elseif o >= 175 and o <= 196 then
			o, d = (o + (-147)), u.Instance
		elseif o == 251 then
			r, a = false, nil
			return r, a
		else
			break
		end
	end
	end
end

fn_gc = function(up)
	return function()
	local d, _, g, e, b, c
	_ = 108
	while true do
		if _ <= 56 then
			e = e(b, c)
			up[1].value = e
			return
		elseif _ == 108 then
			g, d, e = 179, 250, up[1].value
			_ = ((e and (222)) or (224))
		elseif _ == 222 then
			_, e = 223, up[1].value
			e, b = e.Disconnect, e
		elseif _ == 223 then
			e(b)
			_ = (((d > g) and (224)) or (108))
		elseif _ >= 224 then
			b = up[2].value
			c, e = fn_Le({h[4], h[5], h[3]}), b.JumpRequest
			e, _, b = e.Connect, 56, e
		else
			break
		end
	end
	end
end

fn_Ka = function(up)
	return function(i)
	local _, g, d, c, b, a
	_ = 33
	while true do
		if _ == 33 then
			a, g, up[1].value = 94, 43, i
			_ = ((i and (81)) or (248))
		elseif _ >= 34 and _ <= 52 then
			b = up[2].value
			c, _, b = b, (97 - _), b.Disconnect
		elseif _ == 53 then
			b(c)
			_ = (((g <= a) and (273 - _)) or (157))
		elseif _ >= 54 and _ <= 80 then
			b = up[2].value
			_, c, b = 221, b, b.Disconnect
		elseif _ >= 81 and _ <= 156 then
			b = up[2].value
			_ = ((b and (44)) or (220))
		elseif _ == 157 then
			return
		elseif _ >= 158 and _ <= 219 then
			_, b = 157, b(c, d)
			up[2].value = b
		elseif _ == 220 then
			c = up[3].value
			_, d, b = (399 - _), fn_qe(), c.Idled
			b, c = b.Connect, b
		elseif _ == 221 then
			b(c)
			b = nil
			up[2].value = b
			_ = (((g > a) and (_ + (-188))) or (157))
		elseif _ >= 222 then
			a, b, g = 186, up[2].value, 14
			_ = ((b and (_ + (-168))) or (157))
		else
			break
		end
	end
	end
end

fn_ld = function(up)
	return function(e)
	local b, c, _
	_ = 129
	while true do
		if _ <= 61 then
			_ = (15494 / _)
			b(c)
		elseif _ >= 62 and _ <= 128 then
			b, _, c = up[3].value, 152, false
		elseif _ == 129 then
			up[1].value, b = e, up[2].value
			_ = ((b and (105)) or (254))
		elseif _ == 152 then
			_ = 61
			b(c)
			c = true
		elseif _ >= 153 then
			return
		else
			break
		end
	end
	end
end

fn_zc = function()
	return function()
	return
	end
end

fn_M = function(up)
	return function(i)
	local d, e, g, a, _, j, c
	_ = 197
	while true do
		if _ == 33 then
			return
		elseif _ >= 34 and _ <= 88 then
			c = c(d, g, a)
			up[1].value = c
			_ = (((e >= g) and (33)) or (197))
		elseif _ == 89 then
			_, d = (176 - _), d(g)
			a, g = 10, 1
		elseif _ >= 90 and _ <= 173 then
			d = math
			c, g = d.clamp, d
			d, _, g = g.floor, 89, j
		elseif _ == 197 then
			_, e, c, j = 247, 214, i, tonumber
		elseif _ == 247 then
			j = j(c)
			_ = ((j and (173)) or 33)
		else
			break
		end
	end
	end
end

fn_ib = function(up)
	return function(i)
	local a, g, k, e, d, l, _, j, c
	_ = 220
	while true do
		if _ <= 17 then
			g = "تم إيقاف القفزة المعززة"
			_ = (((k <= d) and (138)) or (154))
		elseif _ == 18 then
			_ = 138
			j(c, l)
		elseif _ >= 19 and _ <= 40 then
			j()
			l, j, e = {}, up[4].value, _G
			e, a = "Arabic", e.SelectedLanguage
			g = (a == e)
			_ = ((g and (43 - _)) or (6160 / _))
		elseif _ >= 41 and _ <= 60 then
			_, k, d, j = 40, 199, 10, up[3].value
		elseif _ >= 61 and _ <= 67 then
			j()
			j, e, l = up[4].value, _G, {}
			a, e = e.SelectedLanguage, "Arabic"
			g = (a == e)
			_ = ((g and (139)) or (192 - _))
		elseif _ >= 68 and _ <= 74 then
			g = "Power Jump disabled"
			_ = (((k >= d) and (240)) or (220))
		elseif _ >= 75 and _ <= 124 then
			_ = (12006 / _)
			j(c, l)
		elseif _ == 125 then
			d, k = 92, 50
			_ = ((g and (19000 / _)) or (140))
		elseif _ >= 126 and _ <= 138 then
			return
		elseif _ == 139 then
			_, g = 125, "تم تفعيل القفزة المعززة"
		elseif _ == 140 then
			g = "Power Jump enabled"
			_ = (((k <= d) and (152)) or (220))
		elseif _ >= 141 and _ <= 143 then
			_, j = 67, up[2].value
		elseif _ >= 144 and _ <= 152 then
			_, l.Title = 87, g
			g = ""
			l.Content = g
			g = 3
			l.Duration = g
			c, j = j, j.Notify
		elseif _ >= 153 and _ <= 154 then
			d, k = 208, 228
			_ = ((g and (36960 / _)) or (74))
		elseif _ == 220 then
			up[1].value = i
			_ = ((i and (143)) or (60))
		elseif _ >= 221 then
			_, l.Title = 18, g
			g = ""
			l.Content = g
			g = 3
			l.Duration = g
			c, j = j, j.Notify
		else
			break
		end
	end
	end
end

fn_sc = function(up)
	return function(i)
	local p, b, a, n, m, j, d, r, k, o, g, c, e, s, _, t, q
	o = 63
	while true do
		if o <= 1 then
			m, g = 196, 206
			o = ((s and (88)) or (195))
		elseif o >= 2 and o <= 6 then
			j = j(c, t)
			o = ((j and (67)) or (144))
		elseif o == 7 then
			s = a
			o = ((s and (135 - o)) or (167))
		elseif o == 8 then
			s = false
			o, a.Visible = 87, s
		elseif o == 9 then
			r, j, o, g, c, t, m = 2, sethiddenproperty, (o + 28), 219, up[2].value, "Technology", 96
		elseif o >= 10 and o <= 13 then
			k, o, b, s = "BloomEffect", (o + 164), a, a.IsA
		elseif o == 14 then
			p, e = 45, 248
			o = ((s and (1442 / o)) or (52))
		elseif o >= 15 and o <= 20 then
			g, s, m, p, e = 109, a, 159, 9, 163
			o = ((s and (3270 / o)) or (o + 58))
		elseif o >= 21 and o <= 24 then
			o = 87
			s(b)
		elseif o == 25 then
			j = j(c, t)
			o = ((j and (213 - o)) or (244 - o))
		elseif o >= 26 and o <= 32 then
			s = s(b, k)
			o = ((s and (237)) or (68))
		elseif o == 33 then
			c, t = c(t)
			j, c, t = iter(j, c, t)
			r, a = j(c, t)
			t = r
			o = (((t == nil) and (o + (-24))) or (7755 / o))
		elseif o == 34 then
			o, k, s, b = 32, "Fire", a.IsA, a
		elseif o == 35 then
			o = ((s and (221)) or (53))
		elseif o == 36 then
			g, m = 245, 150
			o = ((s and (81)) or (77))
		elseif o == 37 then
			j(c, t, r)
			j, c = c, 0
			j.GlobalShadows = c
			o, c = 25, 9000000000
			j.FogEnd = c
			c = 0
			j.Brightness = c
			j, t = workspace, "Terrain"
			j, c = j.FindFirstChildOfClass, j
		elseif o == 38 then
			r, a = j(c, t)
			t = r
			o = (((t == nil) and (48)) or (146))
		elseif o == 39 then
			s = false
			o, a.Enabled = 87, s
		elseif o == 40 then
			s, o, b = a.Destroy, 44, a
		elseif o == 41 then
			s = 0
			a.TextureId = s
			o = (((m <= s) and (158)) or (o + 46))
		elseif o >= 42 and o <= 43 then
			j(c)
			o, j, c = 229, next, workspace
			t, c = c, c.GetDescendants
		elseif o >= 44 and o <= 45 then
			o = 87
			s(b)
		elseif o == 46 then
			s, k, o, b = a.IsA, "Attachment", (17066 / o), a
		elseif o >= 47 and o <= 48 then
			m, c = 29, {}
			j = c
			up[3].value, j, c = j, up[2].value, true
			j.GlobalShadows = c
			c = 100000
			j.FogEnd = c
			c = 1
			o, j.Brightness = (96 / o), c
			j, t = workspace, "Terrain"
			j, c = j.FindFirstChildOfClass, j
		elseif o >= 49 and o <= 51 then
			o = ((s and (130)) or (6375 / o))
		elseif o == 52 then
			s, n, q = a, 6, 130
			o = ((s and (5824 / o)) or (52 / o))
		elseif o == 53 then
			s = a
			o = ((s and (o + (-7))) or (230 - o))
		elseif o >= 54 and o <= 55 then
			m = 160
			o = ((s and (41)) or (1870 / o))
		elseif o >= 56 and o <= 57 then
			o = ((s and (192 - o)) or (o + 127))
		elseif o >= 58 and o <= 59 then
			s = 1
			a.BlastPressure = s
			a.BlastRadius = s
			o = (((_ <= s) and (14160 / o)) or (87))
		elseif o >= 60 and o <= 62 then
			o, s = 51, s(b, k)
		elseif o == 63 then
			g, up[1].value, m = 158, i, 31
			o = ((i and (132)) or (156))
		elseif o == 64 then
			j, c = next, up[2].value
			o, c, t = (2112 / o), c.GetDescendants, c
		elseif o >= 65 and o <= 67 then
			c = 0.5
			j.WaterReflectance = c
			c = 0
			j.WaterTransparency = c
			c = 0.5
			j.WaterWaveSize = c
			j.WaterWaveSpeed = c
			o = (((m < c) and (162)) or (144))
		elseif o == 68 then
			k, s, o, b = "SpotLight", a.IsA, 255, a
		elseif o == 69 then
			o, s = (o + 55), s(b, k)
		elseif o == 70 then
			s = "Disabled"
			a.LevelOfDetail = s
			s = "Nonatomic"
			a.ModelStreamingMode = s
			o = (((m >= g) and (128)) or (87))
		elseif o >= 71 and o <= 73 then
			m, g = 201, 240
			o = ((s and (70)) or (10804 / o))
		elseif o >= 74 and o <= 76 then
			s = s(b, k)
			o = (((m < g) and (14136 / o)) or (11856 / o))
		elseif o == 77 then
			s = a
			o = ((s and (105)) or (158))
		elseif o == 78 then
			s = s(b, k)
			o = (((m > g) and (183 - o)) or (o + 12))
		elseif o >= 79 and o <= 81 then
			o, s = (168 - o), false
			a.CastShadow = s
			s = "Plastic"
			a.Material = s
			s = 0
			a.Reflectance = s
			s = ""
			a.MaterialVariant = s
		elseif o == 82 then
			c(t, r, a)
			c = 0
			j.WaterReflectance = c
			c = 0.7
			j.WaterTransparency = c
			c = 0
			o, j.WaterWaveSize = 219, c
			j.WaterWaveSpeed = c
		elseif o >= 83 and o <= 84 then
			s = s(b, k)
			o = (((p > e) and (o + 170)) or (14))
		elseif o >= 85 and o <= 87 then
			r, a = j(c, t)
			t = r
			o = (((t == nil) and (64)) or (15))
		elseif o >= 88 and o <= 89 then
			s = false
			a.Enabled = s
			o = (((m >= g) and (254)) or (87))
		elseif o >= 90 and o <= 91 then
			o = ((s and (204)) or (200))
		elseif o == 92 then
			b = b(k, d)
			o, s = (128 - o), (not b)
		elseif o == 93 then
			s(b)
			o = (((m >= g) and (124)) or (3534 / o))
		elseif o >= 94 and o <= 99 then
			j, c, t = j(c)
			j, c, t = iter(j, c, t)
			r, a = j(c, t)
			t = r
			o = (((t == nil) and (144 - o)) or (146))
		elseif o == 100 then
			s = s(b, k)
			o = (((m > g) and (151)) or (13000 / o))
		elseif o >= 101 and o <= 102 then
			k, s, o, b = "Smoke", a.IsA, (179 - o), a
		elseif o >= 103 and o <= 104 then
			s = false
			o, a.Enabled = 87, s
		elseif o == 105 then
			o, k, s, b = (347 - o), "Decal", a.IsA, a
		elseif o == 106 then
			m = 40
			o = ((s and (349 - o)) or (16430 / o))
		elseif o >= 107 and o <= 112 then
			o, s, k, b = (294 - o), a.IsA, "Beam", a
		elseif o >= 113 and o <= 115 then
			s = s(b, k)
			o = (((m <= g) and (6325 / o)) or (o + 15))
		elseif o >= 116 and o <= 118 then
			s = s(b, k)
			o = ((s and (345 - o)) or (209))
		elseif o >= 119 and o <= 121 then
			o, b, d, k = 92, a.IsA, "MeshPart", a
		elseif o >= 122 and o <= 123 then
			o, s, b, k = 170, a.IsA, a, "Debris"
		elseif o == 124 then
			g, m = 180, 173
			o = ((s and (186)) or (o + 125))
		elseif o >= 125 and o <= 127 then
			o, s, k, b = (225 - o), a.IsA, "Clouds", a
		elseif o == 128 then
			o, s, b, k = (o + 683), a.IsA, a, "MaterialVariant"
		elseif o >= 129 and o <= 131 then
			o = ((s and (o + (-73))) or (162))
		elseif o == 132 then
			j, o, _, c = setfpscap, (5676 / o), 218, 999999999
		elseif o >= 133 and o <= 134 then
			s = 1
			a.Transparency = s
			o = (((m >= s) and (220 - o)) or (253))
		elseif o == 135 then
			o, s, b = 233, a.Destroy, a
		elseif o >= 136 and o <= 139 then
			t(r, a)
			r = workspace
			t, a = r.DescendantAdded, fn_Se()
			r, o, t = t, 214, t.Connect
		elseif o == 140 then
			s = s(b, k)
			o = (((m > g) and (81)) or (158))
		elseif o == 141 then
			o, k, s, b = 118, "Sky", a.IsA, a
		elseif o >= 142 and o <= 144 then
			return
		elseif o == 145 then
			s = s(b, k)
			o = ((s and (14)) or (o + 14))
		elseif o == 146 then
			o = ((a and (169)) or (o + (-108)))
		elseif o >= 147 and o <= 148 then
			s = a
			o = ((s and (179)) or (184 - o))
		elseif o == 149 then
			s = s(b, k)
			o = (((q >= n) and (o + 87)) or (5960 / o))
		elseif o >= 150 and o <= 153 then
			o, s, k, b = (34126 / o), a.IsA, "MeshPart", a
		elseif o == 154 then
			s = a
			o = ((s and (18942 / o)) or (5390 / o))
		elseif o == 155 then
			s, g, m = a, 236, 134
			o = ((s and (352 - o)) or (8525 / o))
		elseif o == 156 then
			j, o, c = pairs, 96, up[3].value
		elseif o >= 157 and o <= 158 then
			m = 164
			o = ((s and (133)) or (253))
		elseif o == 159 then
			k, o, s, b = "Trail", 84, a.IsA, a
		elseif o >= 160 and o <= 161 then
			s = s(b, k)
			o = ((s and (121)) or (36))
		elseif o == 162 then
			k, b, o, s = "ColorCorrectionEffect", a, (30942 / o), a.IsA
		elseif o >= 163 and o <= 167 then
			o = ((s and (o + 87)) or (o + (-80)))
		elseif o == 168 then
			s, k, b, g, o, m = a.IsA, "ParticleEmitter", a, 31, (o + (-23)), 191
		elseif o == 169 then
			o, b, s = 93, a, a.Disconnect
		elseif o == 170 then
			s = s(b, k)
			o = (((p <= e) and (35)) or (419 - o))
		elseif o >= 171 and o <= 174 then
			s = s(b, k)
			o = (((m <= g) and (41934 / o)) or (179))
		elseif o >= 175 and o <= 177 then
			o = ((s and (8)) or (7))
		elseif o >= 178 and o <= 179 then
			s, o, k, b = a.IsA, 160, "BasePart", a
		elseif o == 180 then
			o, s, b, k = (o + (-31)), a.IsA, a, "SurfaceAppearance"
		elseif o == 181 then
			s = s(b, k)
			o = (((q > n) and (o + (-122))) or (385 - o))
		elseif o == 182 then
			s = s(b, k)
			o = (((m > g) and (o + (-181))) or (312 - o))
		elseif o >= 183 and o <= 184 then
			r, a = j(c, t)
			t = r
			o = (((t == nil) and (193 - o)) or (419 - o))
		elseif o >= 185 and o <= 186 then
			g, m = 141, 100
			o = ((s and (51)) or (o + 8))
		elseif o >= 187 and o <= 189 then
			o, a, c, t, r = (o + (-106)), false, sethiddenproperty, j, "Decoration"
		elseif o == 190 then
			s = s(b, k)
			o = (((m < g) and (46)) or (o + (-117)))
		elseif o == 191 then
			o, s = 57, s(b, k)
		elseif o >= 192 and o <= 194 then
			b, o, s, k = a, 61, a.IsA, "DepthOfFieldEffect"
		elseif o == 195 then
			s = a
			o = ((s and (o + (-15))) or (236))
		elseif o >= 196 and o <= 197 then
			o, k, b, s = (312 - o), "SpecialMesh", a, a.IsA
		elseif o >= 198 and o <= 200 then
			s, k, o, b = a.IsA, "Sparkles", (381 - o), a
		elseif o >= 201 and o <= 203 then
			s = s(b, k)
			o = (((m >= g) and (11110 / o)) or (227))
		elseif o == 204 then
			o = ((s and (39)) or (225))
		elseif o >= 205 and o <= 208 then
			c = c(t, r)
			r = table
			o, t, r, a = (28773 / o), r.insert, up[3].value, c
		elseif o == 209 then
			o, b, s, k = 202, a, a.IsA, "Atmosphere"
		elseif o == 210 then
			s, o, b, k = a.IsA, 140, a, "Texture"
		elseif o >= 211 and o <= 212 then
			r(a, s)
			o = (((m > g) and (35)) or (144))
		elseif o >= 213 and o <= 214 then
			t = t(r, a)
			o, a = 212, table
			r, a, s = a.insert, up[3].value, t
		elseif o >= 215 and o <= 218 then
			o, b, k, s = (o + (-28)), a, "Model", a.IsA
		elseif o >= 219 and o <= 220 then
			o, t = 207, up[2].value
			r, c = fn_Re(), t.ChildAdded
			c, t = c.Connect, c
		elseif o == 221 then
			b, o, s = a, 21, a.Destroy
		elseif o >= 222 and o <= 225 then
			o, k, b, s = (o + 7), "Explosion", a, a.IsA
		elseif o == 226 then
			s = s(b, k)
			o = (((m <= g) and (23956 / o)) or (133))
		elseif o >= 227 and o <= 228 then
			m, g = 34, 130
			o = ((s and (468 - o)) or (10))
		elseif o == 229 then
			c, t = c(t)
			j, c, t = iter(j, c, t)
			r, a = j(c, t)
			t = r
			o = (((t == nil) and (64)) or (o + (-214)))
		elseif o >= 230 and o <= 232 then
			s = s(b, k)
			o = ((s and (o + (-173))) or (o + (-64)))
		elseif o == 233 then
			o = 184
			s(b)
		elseif o >= 234 and o <= 235 then
			s, g, m = a, 228, 7
			o = ((s and (141)) or (57))
		elseif o == 236 then
			o = ((s and (9440 / o)) or (o + (-82)))
		elseif o >= 237 and o <= 239 then
			q, m, g, n = 110, 36, 232, 227
			o = ((s and (90)) or (101))
		elseif o == 240 then
			o, b, s, k = 69, a, a.IsA, "BlurEffect"
		elseif o == 241 then
			o = ((s and (124)) or (240))
		elseif o == 242 then
			s = s(b, k)
			o = ((s and (o + (-84))) or (210))
		elseif o >= 243 and o <= 248 then
			s = false
			a.CastShadow = s
			a.DoubleSided = s
			s = "Performance"
			a.RenderFidelity = s
			s = 10385902758728956
			a.TextureID = s
			o = (((m >= s) and (o + (-233))) or (87))
		elseif o >= 249 and o <= 252 then
			s, k, o, b = a.IsA, "SunRaysEffect", 76, a
		elseif o == 253 then
			m, g, s = 208, 251, a
			o = ((s and (151)) or (106))
		elseif o == 254 then
			o, b, s = 546, a, a.Destroy
		elseif o >= 255 and o <= 370 then
			o, s = (60435 / o), s(b, k)
		elseif o == 371 then
			o, s = 177, s(b, k)
		elseif o >= 372 and o <= 546 then
			o = (o + (-459))
			s(b)
		elseif o >= 547 then
			o, s = (978 - o), s(b, k)
		else
			break
		end
	end
	end
end

fn_pd = function(up)
	return function(i)
	local k, l, _, b, a, m, j, d, c, e, n
	_ = 24
	while true do
		if _ == 18 then
			j = j(c)
			c = j
			_ = ((c and (164)) or 176)
		elseif _ == 24 then
			_, c, j = 18, i, tonumber
		elseif _ == 74 then
			d = d(m)
			b = (k .. d)
			a = (e .. b)
			n.Content = a
			_, a = 151, 1.5
			n.Duration = a
			l, c = c, c.Notify
		elseif _ == 149 then
			a = a(e)
			n.Title = a
			b, _, e = "autoHoldTimer", 221, up[3].value
		elseif _ == 151 then
			_ = 219
			c(l, n)
		elseif _ >= 152 and _ <= 164 then
			_, l = (28864 / _), 0
			c = (j >= l)
		elseif _ == 176 then
			_ = ((c and 246) or 219)
		elseif _ == 219 then
			return
		elseif _ == 221 then
			e = e(b)
			k, m, _, d = ": ", j, 74, tostring
		elseif _ == 246 then
			c, e, n, _, a, up[1].value = up[2].value, "notification", {}, 149, up[3].value, j
		else
			break
		end
	end
	end
end

fn_Dd = function(up)
	return function(e)
	local d, g, b, _, c
	_ = 49
	while true do
		if _ <= 48 then
			b(c)
			_ = (((d > g) and (243 - _)) or (55))
		elseif _ == 49 then
			g, d, up[1].value, b = 7, 146, e, up[2].value
			_ = ((b and (55)) or (243))
		elseif _ >= 50 and _ <= 55 then
			_, b, c = 0, up[3].value, up[1].value
		elseif _ >= 56 then
			return
		else
			break
		end
	end
	end
end

fn_Cd = function(up)
	return function(e)
	local b
	b = up[1].value
	b.shiftLockA = e
	return
	end
end

fn_yb = function(up)
	return function(i)
	local l, m, b, d, n, a, e, c, j, o, k, g
	o = 71
	while true do
		if o == 22 then
			a = a(e)
			o, n.Title = 212, a
			b, e = "strafeAmplitude", up[3].value
		elseif o == 57 then
			j = j(c)
			c = j
			o = ((c and 81) or (189))
		elseif o == 71 then
			j, g, o, c = tonumber, 47, 57, i
		elseif o == 81 then
			l = 0
			c = (j > l)
			o = (((g < l) and 242) or 189)
		elseif o == 95 then
			o = 194
			c(l, n)
		elseif o == 153 then
			d = d(m)
			b = (k .. d)
			a = (e .. b)
			n.Content = a
			a = 1.5
			o, n.Duration = 95, a
			c, l = c.Notify, c
		elseif o == 189 then
			o = ((c and 242) or 194)
		elseif o == 194 then
			return
		elseif o == 212 then
			e = e(b)
			k, o, m, d = ": ", 153, j, tostring
		elseif o == 242 then
			up[1].value, l = j, _G
			o, c = 22, l.AutoSettings
			c.STRAFE_AMPLITUDE = j
			n, a, c, e = {}, up[3].value, up[2].value, "notification"
		else
			break
		end
	end
	end
end

fn_K = function()
	return function()
	return
	end
end

fn_Tb = function(up)
	return function()
	local l, b, _, e, a, k, c, g, i, j
	_ = 143
	while true do
		if _ <= 12 then
			j = j(c, l)
			_ = ((j and (46)) or (193))
		elseif _ >= 13 and _ <= 17 then
			c = c(l, g)
			c = {value = c}
			l = (not c.value)
			_ = ((l and (73 - _)) or (158))
		elseif _ >= 18 and _ <= 21 then
			i, _, k, b = up[1].value, 28, 194, 45
			j, i = i, i.Disconnect
		elseif _ >= 22 and _ <= 27 then
			g = g(a, e)
			up[1].value, g = g, true
			up[2].value = g
			_ = (((b < k) and (209 - _)) or (_ + 96))
		elseif _ == 28 then
			i(j)
			i = nil
			up[1].value, c = i, game
			j = c.Players
			i = j.LocalPlayer
			j = i.Character
			_ = ((j and (_ + 221)) or (_ + 50))
		elseif _ >= 29 and _ <= 32 then
			c = game
			j = c.Players
			i = j.LocalPlayer
			j = i.Character
			j = {value = j}
			c = (not j.value)
			_ = ((c and (118)) or (182 - _))
		elseif _ >= 33 and _ <= 55 then
			c = false
			_, j.PlatformStand = 193, c
		elseif _ == 56 then
			return
		elseif _ >= 57 and _ <= 76 then
			c = c(l, g)
			_ = ((c and (92)) or (154 - _))
		elseif _ >= 77 and _ <= 78 then
			j = false
			up[2].value = j
			_ = (((b <= k) and (_ + 109)) or (56))
		elseif _ >= 79 and _ <= 92 then
			l = false
			_, c.Anchored = 78, l
		elseif _ >= 93 and _ <= 125 then
			return
		elseif _ == 126 then
			l = l(g, a)
			_, l = 22, {value = l}
			g = true
			l.value.Anchored = g
			a = up[4].value
			e, g = fn_Ge({j, l, h[3], c}), a.Heartbeat
			a, g = g, g.Connect
		elseif _ == 143 then
			b, k, i = 114, 164, up[1].value
			_ = ((i and (21)) or (32))
		elseif _ >= 150 and _ <= 157 then
			l, _, c, g = j.value, 17, j.value.FindFirstChildOfClass, "Humanoid"
		elseif _ == 158 then
			l = true
			c.value.PlatformStand = l
			_, g, l, a = (_ + (-32)), j.value, j.value.WaitForChild, "Head"
		elseif _ >= 159 and _ <= 187 then
			return
		elseif _ >= 188 and _ <= 193 then
			_, c, g = 76, i.Character, "Head"
			l, c = c, c.FindFirstChild
		elseif _ >= 194 then
			l, j = "Humanoid", i.Character
			_, j, c = (2988 / _), j.FindFirstChildOfClass, j
		else
			break
		end
	end
	end
end

fn_Oc = function(up)
	return function(i)
	local d, b, a, c, _, g
	_ = 255
	while true do
		if _ <= 23 then
			c = c(d, g)
			_ = ((c and (187)) or (169))
		elseif _ == 38 then
			c = c(d, g)
			_ = ((c and 98) or 97)
		elseif _ == 72 then
			_, a, g = 120, d.Value, tostring
		elseif _ == 95 then
			b = b(c, d)
			_ = ((b and (210)) or 169)
		elseif _ == 97 then
			d = "0"
			return d
		elseif _ == 98 then
			_, d, g, a = 124, c.FindFirstChild, c, i
		elseif _ == 120 then
			g = pack(g(a))
			return unpack(g)
		elseif _ == 124 then
			d = d(g, a)
			_ = ((d and 72) or 97)
		elseif _ >= 125 and _ <= 167 then
			d = pack(d(g))
			return unpack(d)
		elseif _ == 169 then
			g, c = "Stats", up[1].value
			d, _, c = c, 38, c.FindFirstChild
		elseif _ >= 187 and _ <= 209 then
			g, _, d = c.Value, (_ + (-20)), tostring
		elseif _ == 210 then
			_, g, c, d = 23, i, b.FindFirstChild, b
		elseif _ == 255 then
			d, b = "leaderstats", up[1].value
			b, _, c = b.FindFirstChild, 95, b
		else
			break
		end
	end
	end
end

fn_mb = function(up)
	return function(i)
	local e, _, j, c, d, a
	_ = 164
	while true do
		if _ == 7 then
			_, d = 226, c
		elseif _ == 42 then
			return d
		elseif _ == 164 then
			_, i = 185, {value = i}
			j, c = pcall, fn_we({h[1], i})
		elseif _ == 185 then
			j, c = j(c)
			d = j
			_ = ((d and 7) or 226)
		elseif _ == 226 then
			e, a = 56, 171
			_ = ((d and 42) or 242)
		elseif _ == 242 then
			d = nil
			_ = (((a < e) and (226)) or (42))
		else
			break
		end
	end
	end
end

fn_Ab = function()
	return function(i)
	local b, g, d, a, j, o, c, l, n, k, e, m
	o = 106
	while true do
		if o <= 6 then
			o, e = (151 - o), e(b, k)
		elseif o == 22 then
			l, o, j, c = "Head", 62, i.FindFirstChild, i
		elseif o == 25 then
			o, k, b = (4475 / o), e, e.Destroy
		elseif o >= 26 and o <= 28 then
			d, o, k, b = "SurfaceAppearance", 235, e, e.IsA
		elseif o >= 29 and o <= 37 then
			o, e = (o + 26), e(b, k)
		elseif o == 38 then
			c, l, n = c(unpack(l))
			c, l, n = iter(c, l, n)
			a, e = c(l, n)
			n = a
			o = (((n == nil) and (166)) or (222))
		elseif o >= 39 and o <= 41 then
			o = ((e and (87)) or (184 - o))
		elseif o >= 42 and o <= 55 then
			o, e = 197, e(b, k)
		elseif o == 56 then
			o = ((e and (41)) or (80))
		elseif o >= 57 and o <= 61 then
			o, b, e, k = 172, a, a.IsA, "Accessory"
		elseif o == 62 then
			j = j(c, l)
			o = ((j and (147)) or (166))
		elseif o == 65 then
			o, c = 210, pack(c(l))
		elseif o >= 66 and o <= 79 then
			o, l = (o + (-41)), pack(l(n))
		elseif o == 80 then
			b, k, o, e = a, "ShirtGraphic", (305 - o), a.IsA
		elseif o >= 81 and o <= 84 then
			b, o, e = a, 135, a.Destroy
		elseif o >= 85 and o <= 87 then
			o = ((e and (197)) or (17400 / o))
		elseif o == 106 then
			l, o, j, c = i, 65, ipairs, i.GetChildren
		elseif o >= 107 and o <= 113 then
			m, g = 244, 185
			o = ((e and (o + (-54))) or (252))
		elseif o == 114 then
			m, g = 36, 253
			o = ((b and (25)) or (136))
		elseif o >= 115 and o <= 128 then
			o, b, k, e = (27489 / o), a, "Shirt", a.IsA
		elseif o == 129 then
			n, a = j(c, l)
			l = n
			o = (((l == nil) and (22)) or (7869 / o))
		elseif o >= 130 and o <= 135 then
			o = (17415 / o)
			e(b)
		elseif o == 136 then
			a, e = c(l, n)
			n = a
			o = (((n == nil) and (302 - o)) or (222))
		elseif o >= 137 and o <= 143 then
			o, e, k, b = 196, a.IsA, "BodyColors", a
		elseif o >= 144 and o <= 145 then
			o = ((e and (84)) or (18705 / o))
		elseif o >= 146 and o <= 147 then
			c, o, n, l = ipairs, (11613 / o), j, j.GetChildren
		elseif o >= 148 and o <= 166 then
			return
		elseif o >= 167 and o <= 172 then
			e = e(b, k)
			o = ((e and (110)) or (20468 / o))
		elseif o >= 173 and o <= 177 then
			o, k, e, b = (183 - o), "TShirt", a.IsA, a
		elseif o >= 178 and o <= 179 then
			b(k)
			o = (((m > g) and (25597 / o)) or (o + (-43)))
		elseif o >= 180 and o <= 196 then
			o, e = 87, e(b, k)
		elseif o == 197 then
			o = ((e and (o + (-52))) or (o + (-20)))
		elseif o >= 198 and o <= 200 then
			b, k, o, e = a, "CharacterMesh", 51, a.IsA
		elseif o == 210 then
			j, c, l = j(unpack(c))
			j, c, l = iter(j, c, l)
			n, a = j(c, l)
			l = n
			o = (((l == nil) and 22) or (61))
		elseif o >= 211 and o <= 221 then
			b = b(k, d)
			o = ((b and (114)) or (28))
		elseif o == 222 then
			k, o, b, d = e, 213, e.IsA, "Decal"
		elseif o >= 223 and o <= 230 then
			e = e(b, k)
			o = (((m > g) and (9225 / o)) or (84))
		elseif o == 231 then
			o, e = 110, e(b, k)
		elseif o >= 232 and o <= 235 then
			o, b = (26790 / o), b(k, d)
		elseif o >= 236 then
			o, e, b, k = (o + (-222)), a.IsA, a, "Pants"
		else
			break
		end
	end
	end
end

fn_Lc = function()
	return function(i, j)
	local p, c, _, e, a, d, g, m, o, b, k, l
	o = 248
	while true do
		if o <= 3 then
			o, d, _, g, k, b = 93, j, 15, 187, e, e.FindFirstChild
		elseif o >= 4 and o <= 71 then
			return e, b
		elseif o >= 72 and o <= 91 then
			b = b(k, d)
			o = ((b and (3)) or (125))
		elseif o == 92 then
			b, o, d, k = e.IsA, (171 - o), "BasePart", e
		elseif o == 93 then
			b = b(k, d)
			k = b
			o = ((k and (298 - o)) or (176))
		elseif o >= 94 and o <= 136 then
			a, e = c(l, p)
			p = a
			o = (((p == nil) and (221)) or (92))
		elseif o == 137 then
			k = k(d, m)
			o = (((g > _) and (24112 / o)) or (221))
		elseif o >= 138 and o <= 203 then
			o = ((k and (12496 / o)) or (125))
		elseif o == 204 then
			c, l, p = c(unpack(l))
			c, l, p = iter(c, l, p)
			a, e = c(l, p)
			p = a
			o = (((p == nil) and (221)) or (92))
		elseif o == 205 then
			o, k, m, d = 137, b.IsA, "Attachment", b
		elseif o == 219 then
			o, l = 204, pack(l(p))
		elseif o >= 220 and o <= 221 then
			return
		elseif o == 248 then
			p, o, l, c = i, 219, i.GetChildren, ipairs
		else
			break
		end
	end
	end
end

fn_Pc = function(up)
	return function(i, j)
	local l, b, o, n, e, d, q, c, g, k, a, m, p
	o = 249
	while true do
		if o <= 0 then
			p = (not l)
			o = ((p and (o + 246)) or (100))
		elseif o >= 1 and o <= 8 then
			o, a = (896 / o), pack(a(e))
		elseif o >= 9 and o <= 23 then
			p(a)
			return
		elseif o == 24 then
			e = e(b, k)
			p = e
			e = (not p)
			o = ((e and (o + 12)) or (78 - o))
		elseif o == 25 then
			p = p(a, e)
			o, l = (236 - o), (not p)
		elseif o >= 26 and o <= 32 then
			b, k = p(a, e)
			e = b
			o = (((e == nil) and (0)) or (182))
		elseif o >= 33 and o <= 35 then
			e, o, p, l, a = c, (280 / o), ipairs, nil, c.GetChildren
		elseif o == 36 then
			e, o, b = j.Destroy, (104 - o), j
		elseif o >= 37 and o <= 54 then
			d, b = CFrame, p.CFrame
			o, k, d, m = (195 - o), d.new, 0, 0.5
			g = d
		elseif o >= 55 and o <= 63 then
			o = ((e and (12462 / o)) or (138))
		elseif o == 64 then
			c = c(l, p)
			l = (not c)
			o = ((l and (211)) or (122))
		elseif o >= 65 and o <= 99 then
			e(b)
			return
		elseif o >= 100 and o <= 101 then
			p, a, o, e = up[1].value, i, (20700 / o), l.Name
		elseif o == 102 then
			o, k = 115, k(d)
			e = (b * k)
			c.CFrame = e
		elseif o >= 103 and o <= 111 then
			o, e = 62, a
		elseif o == 112 then
			p, a, e = p(unpack(a))
			p, a, e = iter(p, a, e)
			b, k = p(a, e)
			e = b
			o = (((e == nil) and (0)) or (182))
		elseif o >= 113 and o <= 115 then
			j.Parent = i
			o, e = 149, false
			c.CanCollide = e
			c.CanTouch = e
			c.CanQuery = e
			e = true
			c.Massless = e
			b = Instance
			b, e = "WeldConstraint", b.new
		elseif o >= 116 and o <= 137 then
			e, o, p, a = "BasePart", (147 - o), c.IsA, c
		elseif o == 138 then
			e, b, o, k = i.FindFirstChild, i, 24, "Head"
		elseif o >= 139 and o <= 148 then
			o, k = (256 - o), k(d, m, g)
			e = (b * k)
			c.CFrame = e
		elseif o >= 149 and o <= 181 then
			e = e(b)
			e.Part0 = p
			e.Part1 = c
			e.Parent = c
			return
		elseif o == 182 then
			d, g, o, m = k.IsA, "Attachment", 210, k
		elseif o >= 183 and o <= 200 then
			l = k
			o = (((q <= n) and (o + 11)) or (0))
		elseif o == 201 then
			d, k = a.CFrame, p.CFrame
			b, o, k = (k * d), 102, l.CFrame
			k, d = k.Inverse, k
		elseif o >= 202 and o <= 207 then
			p, a = p(a, e)
			e = p
			o = ((e and (111)) or (12834 / o))
		elseif o >= 208 and o <= 210 then
			d = d(m, g)
			o = ((d and (200)) or (32))
		elseif o == 211 then
			o = ((l and (220)) or (7385 / o))
		elseif o >= 212 and o <= 213 then
			l(p)
			return
		elseif o >= 214 and o <= 245 then
			o, l, p = (46860 / o), j.Destroy, j
		elseif o == 246 then
			a, o, p = j, (5658 / o), j.Destroy
		elseif o == 249 then
			q, n, o, c, p, l = 243, 179, 64, j.FindFirstChild, "Handle", j
		else
			break
		end
	end
	end
end

fn_Td = function()
	return function(i, j)
	local d, m, l, _, e, c, b, k, n, a
	_ = 23
	while true do
		if _ == 15 then
			l, n, a = l(unpack(n))
			l, n, a = iter(l, n, a)
			e, b = l(n, a)
			a = e
			_ = (((a == nil) and 152) or (76))
		elseif _ == 23 then
			_, n, c, l = 155, "Head", i.FindFirstChild, i
		elseif _ == 28 then
			return
		elseif _ >= 29 and _ <= 73 then
			_, k, d = 132, b.Destroy, b
		elseif _ >= 74 and _ <= 76 then
			_, m, k, d = (19304 / _), "Decal", b.IsA, b
		elseif _ == 87 then
			l = l(n)
			n = "face"
			l.Name = n
			a, b = "rbxthumb://type=AvatarHeadShot&id=", "&w=420&h=420"
			e = (j .. b)
			n = (a .. e)
			l.Texture = n
			l.Parent = c
			return
		elseif _ == 89 then
			a, _, l, n = c, 139, ipairs, c.GetChildren
		elseif _ >= 90 and _ <= 131 then
			e, b = l(n, a)
			a = e
			_ = (((a == nil) and (152)) or (7220 / _))
		elseif _ == 132 then
			_ = 95
			k(d)
		elseif _ == 139 then
			_, n = 15, pack(n(a))
		elseif _ == 152 then
			n = Instance
			_, n, l = 87, "Decal", n.new
		elseif _ == 155 then
			c = c(l, n)
			l = (not c)
			_ = ((l and 28) or 89)
		elseif _ >= 156 then
			k = k(d, m)
			_ = ((k and (73)) or (95))
		else
			break
		end
	end
	end
end

fn_Wc = function(up)
	return function(i, j)
	local r, p, g, b, q, o, e, n, s, t, l, _, a, u, d, c, m
	o = 136
	while true do
		if o <= 1 then
			o, s, b = 229, up[7].value, t.value
		elseif o >= 2 and o <= 6 then
			n, g, o, q = "Pants", m.IsA, (o + 135), m
		elseif o == 7 then
			d, m = s(b, u)
			u = d
			o = (((u == nil) and (245)) or (14))
		elseif o >= 8 and o <= 9 then
			o, c = 10, true
			c, t, up[1].value = up[9].value, i, c
		elseif o >= 10 and o <= 12 then
			c = c(t)
			c = {value = c}
			t = (not c.value)
			o = ((t and (41 - o)) or (132))
		elseif o == 13 then
			o = (1651 / o)
			s(b, u)
		elseif o == 14 then
			o, q, g, n = (o + 43), m, m.IsA, "Shirt"
		elseif o == 15 then
			_, p = 193, 36
			o = ((g and (71)) or (o + 209))
		elseif o >= 16 and o <= 19 then
			s = s(b)
			o, a.Title = (3792 / o), s
			b, s = "skinChangeFail", up[8].value
		elseif o == 20 then
			g, q, o, n = m.IsA, m, 24, "CharacterMesh"
		elseif o >= 21 and o <= 23 then
			s, b, u = s(unpack(b))
			s, b, u = iter(s, b, u)
			d, m = s(b, u)
			u = d
			o = (((u == nil) and (48)) or (133))
		elseif o == 24 then
			g = g(q, n)
			o = (((_ < p) and (99)) or (1488 / o))
		elseif o == 25 then
			o, b = 215, pack(b(u))
		elseif o >= 26 and o <= 31 then
			t = false
			up[1].value, t = t, (not j)
			o = ((t and (o + 152)) or (177))
		elseif o == 32 then
			o, g = (1696 / o), g(q, n)
		elseif o >= 33 and o <= 39 then
			q, g, o, n = m, m.IsA, (o + (-7)), "BodyColors"
		elseif o == 40 then
			o, b = (61 - o), pack(b(u))
		elseif o >= 41 and o <= 44 then
			o = ((s and (209)) or (1))
		elseif o >= 45 and o <= 46 then
			o = ((c and (185 - o)) or (174))
		elseif o >= 47 and o <= 48 then
			s, o, b = a.Destroy, (170 - o), a
		elseif o >= 49 and o <= 53 then
			o = ((g and (o + 46)) or (20))
		elseif o >= 54 and o <= 57 then
			g = g(q, n)
			o = ((g and (855 / o)) or (2))
		elseif o >= 58 and o <= 62 then
			c = false
			return c
		elseif o >= 63 and o <= 67 then
			o, n, g, q = (8107 / o), "TShirt", m.IsA, m
		elseif o >= 68 and o <= 70 then
			g = g(q)
			g = {value = g}
			o, g[2] = (o + 33), g
			n, q = fn_mf({h[2], t, g}), pcall
		elseif o == 71 then
			_, p, l, e = 114, 173, 243, 212
			o = ((g and (124 - o)) or (110 - o))
		elseif o >= 72 and o <= 73 then
			d, m = s(b, u)
			u = d
			o = (((u == nil) and (48)) or (133))
		elseif o == 74 then
			r, a = r(a)
			s = (not r)
			o = ((s and (118 - o)) or (9176 / o))
		elseif o >= 75 and o <= 85 then
			o = (13983 / o)
			t(r, a)
		elseif o == 86 then
			d = d(m)
			u.Title = d
			m, o, d = "skinChangeSuccess", (173 - o), up[8].value
		elseif o == 87 then
			d = d(m)
			u.Content = d
			d = 3
			o, u.Duration = (100 - o), d
			b, s = s, s.Notify
		elseif o >= 88 and o <= 98 then
			g = g(q, n)
			o = (((_ > p) and (71)) or (227 - o))
		elseif o == 99 then
			p, _ = 52, 69
			o = ((g and (202)) or (o + (-32)))
		elseif o >= 100 and o <= 102 then
			d = d(m)
			o, u.Title = (19992 / o), d
			m, d = "skinChangeFail", up[8].value
		elseif o == 103 then
			o = (7519 / o)
			q(n)
		elseif o >= 104 and o <= 116 then
			s(b, u)
			o = (((_ > d) and (o + 33)) or (337 - o))
		elseif o >= 117 and o <= 118 then
			g = g(q, n)
			o = ((g and (222)) or (73))
		elseif o >= 119 and o <= 121 then
			g = g(q, n)
			o = (((e <= l) and (o + 81)) or (127))
		elseif o == 122 then
			s(b)
			s, up[10].value = false, i
			s, up[1].value = (not j), s
			o = ((s and (225)) or (o + 5))
		elseif o >= 123 and o <= 126 then
			o, s = (5456 / o), (not a)
		elseif o == 127 then
			s = true
			return s
		elseif o >= 128 and o <= 132 then
			_, r = 30, up[3].value
			t = r.Character
			t = {value = t}
			r = (not t.value)
			o = ((r and (o + 110)) or (287 - o))
		elseif o == 133 then
			g, q, o, n = m.IsA, m, 118, "Accessory"
		elseif o >= 134 and o <= 135 then
			u, s, o, m, d = {}, up[4].value, 102, "notification", up[8].value
		elseif o == 136 then
			c = up[1].value
			o = ((c and (46)) or (221))
		elseif o == 137 then
			o, g = (152 - o), g(q, n)
		elseif o >= 138 and o <= 148 then
			o = ((c and (62)) or (o + (-131)))
		elseif o == 149 then
			s = false
			return s
		elseif o >= 150 and o <= 155 then
			o, r, a = 74, pcall, fn_lf({h[5], c})
		elseif o >= 156 and o <= 174 then
			o, t = (313 - o), ""
			c = (i == t)
		elseif o >= 175 and o <= 176 then
			s(b, u)
			u, b, o, s = a, a.GetChildren, 40, ipairs
		elseif o == 177 then
			t = false
			return t
		elseif o >= 178 and o <= 183 then
			o, a, t, s, b = 16, {}, up[4].value, up[8].value, "notification"
		elseif o >= 184 and o <= 191 then
			g, o, q = m.Clone, 212, m
		elseif o >= 192 and o <= 196 then
			d = d(m)
			u.Content = d
			o, d = 116, 3
			u.Duration = d
			s, b = s.Notify, s
		elseif o >= 197 and o <= 202 then
			o = ((g and (191)) or (1414 / o))
		elseif o >= 203 and o <= 209 then
			s = false
			up[1].value, s = s, (not j)
			o = ((s and (135)) or (149))
		elseif o >= 210 and o <= 214 then
			g = g(q)
			g.Parent = t.value
			o = (((_ > p) and (o + (-205))) or (361 - o))
		elseif o == 215 then
			s, b, u = s(unpack(b))
			s, b, u = iter(s, b, u)
			d, m = s(b, u)
			u = d
			o = (((u == nil) and (245)) or (o + (-201)))
		elseif o >= 216 and o <= 221 then
			o, c = 46, (not i)
		elseif o >= 222 and o <= 223 then
			g, o, q = m.Clone, (o + (-152)), m
		elseif o == 224 then
			n, q, o, g = "ShirtGraphic", m, 95, m.IsA
		elseif o == 225 then
			d, m, u, o, s = up[8].value, "notification", {}, 86, up[4].value
		elseif o >= 226 and o <= 229 then
			s(b)
			o, u, s, b = 25, a, ipairs, a.GetChildren
		elseif o >= 230 and o <= 241 then
			s = s(b)
			o, a.Content = 79, s
			s = 3
			a.Duration = s
			t, r = t.Notify, t
		elseif o == 242 then
			r = false
			up[1].value = r
			return r
		elseif o >= 243 then
			o, u, s, b = 176, c.value, up[6].value, t.value
		else
			break
		end
	end
	end
end

fn_Hb = function(up)
	return function(e)
	local b, c, _
	_ = 205
	while true do
		if _ <= 161 then
			return
		elseif _ >= 162 and _ <= 164 then
			_ = 161
			b(c)
		elseif _ == 165 then
			_, c = 164, task
			b, c = c.spawn, fn_Ce({e, a[2], a[1]})
		elseif _ == 205 then
			e = {value = e}
			b = up[1].value
			_ = ((b and (165)) or (161))
		else
			break
		end
	end
	end
end

fn_P = function()
	return function()
	return
	end
end

fn_xd = function(up)
	return function()
	local j, e, g, d, r, _, i, c, b, n, l, o, a, k, m
	o = 66
	while true do
		if o <= 23 then
			a, n = (not r), 132
			o = ((a and (57)) or (2852 / o))
		elseif o == 25 then
			b = {value = b}
			k = {value = k}
			m = up[2].value
			d = m[b.value]
			o = ((d and 38) or (132))
		elseif o == 38 then
			m, o, d = fn_sf({h[2], b, k}), 204, pcall
		elseif o == 39 then
			a = 10
			r = (l < a)
			o = (((n <= a) and 57) or 139)
		elseif o == 48 then
			o, r, b, k, _, e, n = 96, up[10].value, up[8].value, "notification", 250, {}, 95
		elseif o == 52 then
			b = "New random settings generated"
			o = (((n >= _) and (77)) or (176))
		elseif o == 57 then
			n, _, up[1].value, r = 175, 120, c, c.StrafeDistanceInput
			a, up[9].value = _G, r
			r, a = a.AutoSettings, up[9].value
			r.STRAFE_DISTANCE = a
			r = c.StrafeAmplitudeInput
			up[4].value, a = r, _G
			r, a = a.AutoSettings, up[4].value
			r.STRAFE_AMPLITUDE = a
			r = c.StrafeSpeedInput
			a, up[11].value = _G, r
			a, r = up[11].value, a.AutoSettings
			r.STRAFE_SPEED = a
			r = c.FollowDurationInput
			up[3].value, a = r, _G
			r, a = a.AutoSettings, up[3].value
			r.FOLLOW_DURATION = a
			r = c.MinDistanceInput
			up[5].value, a = r, _G
			r, a = a.AutoSettings, up[5].value
			r.MIN_DIST = a
			r = c.RotationSpeedInput
			up[7].value, a = r, _G
			r, a = a.AutoSettings, up[7].value
			r.ROTATION_SPEED = a
			r = c.AdhesionForceInput
			up[6].value, a = r, _G
			a, r = up[6].value, a.AutoSettings
			o, r.ADHESION_FORCE = 59, a
			r, a = pairs, c
		elseif o == 59 then
			r, a, e = r(a)
			r, a, e = iter(r, a, e)
			b, k = r(a, e)
			e = b
			o = (((e == nil) and 48) or 25)
		elseif o == 66 then
			l, j, r = {}, {}, "StrafeDistanceInput"
			l.flag = r
			r = 3
			l.min = r
			r = 12
			l.max = r
			r = 0
			l.decimals = r
			a, c, r = "StrafeAmplitudeInput", l, {}
			r.flag = a
			a = 0.5
			r.min = a
			a = 2.5
			r.max = a
			a = 1
			r.decimals = a
			e, l, a = "StrafeSpeedInput", r, {}
			a.flag = e
			e = 8
			a.min = e
			e = 25
			a.max = e
			e = 0
			a.decimals = e
			r, e, b = a, {}, "FollowDurationInput"
			e.flag = b
			b = 4
			e.min = b
			b = 15
			o, e.max = 157, b
			b = 0
			e.decimals = b
			k, b, a = "MinDistanceInput", {}, e
			b.flag = k
			k = 1
			b.min = k
			k = 4
			b.max = k
			k = 1
			b.decimals = k
			e, d, k = b, "RotationSpeedInput", {}
			k.flag = d
			d = 0.2
			k.min = d
			d = 0.8
			k.max = d
			d = 2
			k.decimals = d
			d, m, b = {}, "AdhesionForceInput", k
			d.flag = m
			m = 1.5
			d.min = m
			m = 5
			d.max = m
			m = 1
			d.decimals = m
			k = d
			j[1], j[2], j[3], j[4], j[5], j[6], j[7] = c, l, r, a, e, b, k
			i = j
			i = {value = i}
			j = fn_rf({i})
			c = j
		elseif o >= 72 and o <= 76 then
			a = a()
			a, c = 1, a
			l = (l + a)
			o = (((n <= a) and (111 - o)) or (238 - o))
		elseif o == 77 then
			o, e.Content = 221, b
			b = 3
			e.Duration = b
			r, a = r.Notify, r
		elseif o == 85 then
			n, _ = 159, 36
			o = ((b and (77)) or 52)
		elseif o == 96 then
			b = b(k)
			e.Title = b
			d = _G
			d, k = "Arabic", d.SelectedLanguage
			b = (k == d)
			o = ((b and 129) or 85)
		elseif o == 120 then
			o, r, e, a, _, n = 228, true, c, pairs, 121, 5
		elseif o >= 121 and o <= 124 then
			o, a = (8928 / o), j
		elseif o == 129 then
			b = "تم توليد إعدادات عشوائية جديدة"
			o = (((n >= _) and (176)) or 85)
		elseif o == 132 then
			b, k = r(a, e)
			e = b
			o = (((e == nil) and (48)) or (25))
		elseif o == 139 then
			o = ((r and 120) or 57)
		elseif o == 143 then
			g = up[1].value
			m = g[k]
			o = (((m ~= d) and (248)) or (o + 33))
		elseif o == 157 then
			c = c()
			o, l = 166, 0
		elseif o == 166 then
			r, n = up[1].value, 169
			o = ((r and 39) or 139)
		elseif o == 176 then
			k, d = a(e, b)
			b = k
			o = (((b == nil) and (23)) or (25168 / o))
		elseif o == 204 then
			d(m)
			o = (((n >= _) and 132) or 77)
		elseif o == 221 then
			r(a, e)
			return
		elseif o == 228 then
			a, e, b = a(e)
			a, e, b = iter(a, e, b)
			k, d = a(e, b)
			b = k
			o = (((b == nil) and (23)) or (143))
		elseif o >= 229 then
			r = false
			o = (((n < _) and (23)) or (11904 / o))
		else
			break
		end
	end
	end
end

fn_Ic = function(up)
	return function(i)
	local _, l, a, j, e, n, c, m, d, b
	_ = 205
	while true do
		if _ <= 0 then
			c = c(l, n)
			_ = ((c and (29)) or (47))
		elseif _ == 1 then
			n.Content = a
			a = 2
			_, n.Duration = 109, a
			c, l = c.Notify, c
		elseif _ >= 2 and _ <= 29 then
			d, m = 181, 164
			_ = ((i and (81)) or (1914 / _))
		elseif _ >= 30 and _ <= 31 then
			a = a(e)
			n.Title = a
			a = i
			_ = ((a and (_ + 59)) or (210 - _))
		elseif _ >= 32 and _ <= 46 then
			a = "تم إيقاف Headless"
			_ = (((d < m) and (128)) or (115 - _))
		elseif _ >= 47 and _ <= 65 then
			a, _, e, c, n = up[5].value, (_ + (-16)), "notification", up[3].value, {}
		elseif _ == 66 then
			_, n, l = 86, c, up[6].value
		elseif _ >= 67 and _ <= 78 then
			b, d, m = _G, 66, 156
			e, b = b.SelectedLanguage, "Arabic"
			a = (e == b)
			_ = ((a and (34)) or (128))
		elseif _ == 79 then
			a = "Headless disabled"
			_ = (((d >= m) and (1)) or (277 - _))
		elseif _ >= 80 and _ <= 81 then
			n, _, l = c, 136, up[4].value
		elseif _ >= 82 and _ <= 86 then
			l(n)
			_ = (((d < m) and (167 - _)) or (47))
		elseif _ >= 87 and _ <= 90 then
			b, m, d = _G, 8, 178
			e, b = b.SelectedLanguage, "Arabic"
			a = (e == b)
			_ = ((a and (330 - _)) or (96))
		elseif _ >= 91 and _ <= 96 then
			d, m = 93, 189
			_ = ((a and (17184 / _)) or (198))
		elseif _ >= 97 and _ <= 109 then
			c(l, n)
			return
		elseif _ >= 110 and _ <= 128 then
			d, m = 72, 20
			_ = ((a and (1)) or (79))
		elseif _ >= 129 and _ <= 178 then
			_ = 47
			l(n)
		elseif _ == 179 then
			_ = ((a and (1)) or (13067 / _))
		elseif _ >= 180 and _ <= 197 then
			n, c, _, l = "Head", j.FindFirstChild, (0 / _), j
		elseif _ >= 198 and _ <= 204 then
			a = "Headless enabled"
			_ = (((d > m) and (13068 / _)) or (179))
		elseif _ == 205 then
			up[1].value, c = i, up[2].value
			j = c.Character
			_ = ((j and (182)) or (47))
		elseif _ >= 206 then
			a = "تم تفعيل Headless"
			_ = (((d < m) and (205)) or (336 - _))
		else
			break
		end
	end
	end
end

fn_Ja = function(up)
	return function(e)
	local c, _, b
	_ = 217
	while true do
		if _ == 92 then
			b(c)
			return
		elseif _ == 217 then
			c, _, b = e, 92, up[1].value
		else
			break
		end
	end
	end
end

fn_A = function()
	return function(i)
	local j, a, e, c, g, d
	e, c = 1, 16
	a, e = (i - e), 9
	a, g = 19, (a / e)
	d = (g * a)
	j = (c + d)
	return j
	end
end

fn_bd = function()
	return function(i)
	local c, g, a, d, j
	a, c = 1, 0.025
	g, a = (i - a), c
	d = (g * a)
	j = (c + d)
	return j
	end
end

fn_ca = function(up)
	return function(i)
	local g, _, d, c, b, a, e, j
	_ = 21
	while true do
		if _ <= 1 then
			_, g = (_ + 111), up[2].value
			d, a = g.RenderStepped, fn_fe({h[4], c, h[5], j, h[3]})
			g, d = d, d.Connect
		elseif _ == 2 then
			b, e = 50, 123
			_ = ((d and 209) or (58))
		elseif _ == 21 then
			_, c, d, g, j = 211, i, "Humanoid", 5, i.WaitForChild
		elseif _ == 55 then
			_, d = 107, up[1].value
			d, g = d.Disconnect, d
		elseif _ >= 56 and _ <= 58 then
			d = up[1].value
			_ = ((d and (55)) or (1))
		elseif _ >= 59 and _ <= 107 then
			d(g)
			d = nil
			up[1].value = d
			_ = (((e <= b) and (21)) or (1))
		elseif _ >= 108 and _ <= 112 then
			d = d(g, a)
			up[1].value = d
			return
		elseif _ == 131 then
			c = c(d, g, a)
			c = {value = c}
			d = (not j.value)
			_ = ((d and 2) or 245)
		elseif _ == 209 then
			return
		elseif _ == 211 then
			j = j(c, d, g)
			j = {value = j}
			c, a, _, g, d = i.WaitForChild, 5, 131, "HumanoidRootPart", i
		elseif _ == 245 then
			_, d = 2, (not c.value)
		else
			break
		end
	end
	end
end

fn_r = function(up)
	return function(i)
	local a, b, g, d, j, c, e, _
	_ = 153
	while true do
		if _ <= 37 then
			_ = ((d and (242)) or (47))
		elseif _ >= 38 and _ <= 47 then
			b, e, d = 88, 50, up[1].value
			_ = ((d and (4183 / _)) or (_ + 125))
		elseif _ >= 48 and _ <= 119 then
			_, d = (14062 / _), up[1].value
			g, d = d, d.Disconnect
		elseif _ == 120 then
			j = j(c, d, g)
			j = {value = j}
			_, j[2] = 133, j
			d, c, a, g = i, i.WaitForChild, 5, "HumanoidRootPart"
		elseif _ == 133 then
			c = c(d, g, a)
			c = {value = c}
			d = (not j.value)
			_ = ((d and (37)) or (248))
		elseif _ == 153 then
			d, c, e, j, _, b, g = "Humanoid", i, 14, i.WaitForChild, 120, 222, 5
		elseif _ >= 154 and _ <= 158 then
			d(g)
			d = nil
			up[1].value = d
			_ = (((e >= b) and (_ + (-5))) or (172))
		elseif _ >= 159 and _ <= 211 then
			g = up[2].value
			_, a, d = (384 - _), fn_Yd({h[4], c, h[5], j, h[3]}), g.RenderStepped
			d, g = d.Connect, d
		elseif _ == 212 then
			d = d(g, a)
			up[1].value = d
			return
		elseif _ >= 213 and _ <= 242 then
			return
		elseif _ >= 243 then
			d = (not c.value)
			_ = (((e > b) and (11656 / _)) or (_ + (-211)))
		else
			break
		end
	end
	end
end

fn_D = function(up)
	return function(e)
	local c, b, _
	_ = 0
	while true do
		if _ == 0 then
			up[1].value = e
			b = up[1].value
			_ = ((b and (92)) or (246))
		elseif _ == 11 then
			_ = (82 - _)
			b(c)
		elseif _ >= 12 and _ <= 25 then
			_, b = (239 - _), up[5].value
			c, b = b, b.Disconnect
		elseif _ >= 26 and _ <= 71 then
			return
		elseif _ >= 72 and _ <= 118 then
			c = up[2].value
			b = c.Character
			_ = ((b and (252)) or (_ + (-21)))
		elseif _ == 119 then
			b, _, c = up[6].value, (20825 / _), up[2].value
			c = c.Character
		elseif _ >= 120 and _ <= 174 then
			_, b, c = (180 - _), up[3].value, up[2].value
			c = c.Character
		elseif _ == 175 then
			_ = 71
			b(c)
		elseif _ >= 176 and _ <= 214 then
			b(c)
			_, b = 71, nil
			up[5].value = b
		elseif _ >= 215 and _ <= 246 then
			b = up[5].value
			_ = ((b and (6150 / _)) or (17466 / _))
		elseif _ >= 247 then
			c, b = "Speed 1", up[4].value
			_ = (((b == c) and (119)) or (42588 / _))
		else
			break
		end
	end
	end
end

fn_yc = function(up)
	return function(i)
	local g, b, c, _, j, e, a
	_ = 30
	while true do
		if _ <= 4 then
			c, _, j = i, (556 / _), up[3].value
		elseif _ >= 5 and _ <= 21 then
			j(c)
			_ = (((g >= a) and (4830 / _)) or (116))
		elseif _ == 30 then
			c, e, _, b = task, 179, 155, 138
			j, c = c.wait, 1
		elseif _ >= 31 and _ <= 115 then
			g, c, j, a = 37, "Speed 1", up[2].value, 100
			_ = (((j == c) and (_ + 173)) or (228 / _))
		elseif _ == 116 then
			return
		elseif _ >= 117 and _ <= 154 then
			j(c)
			_ = (((e <= b) and (_ + (-135))) or (116))
		elseif _ == 155 then
			j(c)
			j = up[1].value
			_ = ((j and (57)) or 116)
		elseif _ >= 156 then
			c, _, j = i, 21, up[4].value
		else
			break
		end
	end
	end
end

fn_cb = function()
	return function(i)
	local _, d, j, e, c, b, g
	_ = 98
	while true do
		if _ <= 82 then
			d, j = "Humanoid", i.Character
			c, _, j = j, (1000 / _), j.FindFirstChild
		elseif _ == 83 then
			g = i.Character
			_, d = (20999 / _), g.Humanoid
			c, d = d.Health, 0
			j = (c > d)
		elseif _ == 98 then
			j = i
			_ = ((j and (191)) or (153))
		elseif _ >= 99 and _ <= 125 then
			j = j(c, d)
			_ = (((e <= b) and (335 - _)) or (83))
		elseif _ >= 126 and _ <= 153 then
			b, e = 162, 145
			_ = ((j and (8)) or (210))
		elseif _ >= 154 and _ <= 191 then
			_, j = 153, i.Character
		elseif _ >= 192 and _ <= 210 then
			_ = ((j and (293 - _)) or (53130 / _))
		elseif _ >= 211 then
			return j
		else
			break
		end
	end
	end
end

fn_C = function(up)
	return function()
	local a, b, i, d, c, _, g
	_ = 249
	while true do
		if _ <= 39 then
			return d
		elseif _ >= 40 and _ <= 87 then
			b = nil
			return b
		elseif _ >= 88 and _ <= 89 then
			d, b, _, c = "Bomb", i.FindFirstChild, (15664 / _), i
		elseif _ == 90 then
			c = c(d, g)
			_ = ((c and (15300 / _)) or (239))
		elseif _ >= 91 and _ <= 142 then
			g, c = "Backpack", up[1].value
			c, _, d = c.FindFirstChild, (8820 / _), c
		elseif _ >= 143 and _ <= 146 then
			d = d(g, a)
			_ = ((d and (182 - _)) or (_ + 96))
		elseif _ == 147 then
			return b
		elseif _ >= 148 and _ <= 170 then
			_, a, d, g = 143, "Bomb", c.FindFirstChild, c
		elseif _ >= 171 and _ <= 178 then
			b = b(c, d)
			_ = ((b and (_ + (-31))) or (98))
		elseif _ >= 179 and _ <= 239 then
			d = nil
			return d
		elseif _ == 249 then
			b = up[1].value
			i = b.Character
			b = (not i)
			_ = ((b and (47)) or (88))
		else
			break
		end
	end
	end
end

fn_wd = function(up)
	return function()
	local b, _, k, l, n, e, c, a, m, d, i, j
	_ = 20
	while true do
		if _ <= 1 then
			e = e(b)
			_ = ((e and (93 - _)) or (_ + 197))
		elseif _ == 2 then
			e = a.Value
			return e
		elseif _ >= 3 and _ <= 19 then
			b = string
			_, e, b = (1062 / _), b.lower, a.Name
		elseif _ == 20 then
			i, _, m, d = up[1].value, 223, 93, 183
		elseif _ >= 21 and _ <= 44 then
			e, _, b = tonumber, 1, a.Text
		elseif _ == 45 then
			e = e(b, k)
			_ = (((d <= m) and (258 - _)) or (204 - _))
		elseif _ >= 46 and _ <= 63 then
			_, c = 154, pack(c(l))
		elseif _ == 64 then
			n, a = j(c, l)
			l = n
			_ = (((l == nil) and (139)) or (162))
		elseif _ >= 65 and _ <= 91 then
			_, e = (244 - _), e(b, k)
		elseif _ >= 92 and _ <= 103 then
			return e
		elseif _ == 104 then
			b, _, e, k = a, 243, a.IsA, "IntValue"
		elseif _ == 106 then
			_, c = 229, pack(c(l))
		elseif _ >= 107 and _ <= 118 then
			e = e(b)
			_, e, k, b = (_ + (-73)), e.find, "time", e
		elseif _ >= 119 and _ <= 132 then
			e = e(b, k)
			_ = ((e and (26400 / _)) or (158))
		elseif _ >= 133 and _ <= 138 then
			j = nil
			return j
		elseif _ == 139 then
			c, _, j, l = i.GetDescendants, (_ + (-79)), ipairs, i
		elseif _ == 147 then
			_, l, c, j = 106, i, i.GetDescendants, ipairs
		elseif _ == 150 then
			e = e(b, k)
			_ = ((e and (151)) or (104))
		elseif _ == 151 then
			_ = ((e and (9)) or (_ + 8))
		elseif _ >= 152 and _ <= 154 then
			j, c, l = j(unpack(c))
			j, c, l = iter(j, c, l)
			n, a = j(c, l)
			l = n
			_ = (((l == nil) and (_ + (-16))) or (32802 / _))
		elseif _ >= 155 and _ <= 158 then
			_ = ((e and (41)) or (356 - _))
		elseif _ == 159 then
			_ = ((e and (318 / _)) or (_ + (-95)))
		elseif _ == 160 then
			j = nil
			return j
		elseif _ == 162 then
			_, e, b, k = 150, a.IsA, a, "NumberValue"
		elseif _ == 176 then
			e = e(b)
			b, _, e, k = e, 86, e.find, "time"
		elseif _ >= 177 and _ <= 198 then
			n, a = j(c, l)
			l = n
			_ = (((l == nil) and (138)) or (213))
		elseif _ >= 199 and _ <= 200 then
			b = string
			_, b, e = 176, a.Name, b.lower
		elseif _ >= 201 and _ <= 213 then
			b, e, _, k = a, a.IsA, 132, "TextLabel"
		elseif _ == 223 then
			i = i()
			j = (not i)
			_ = ((j and 160) or 147)
		elseif _ == 229 then
			j, c, l = j(unpack(c))
			j, c, l = iter(j, c, l)
			n, a = j(c, l)
			l = n
			_ = (((l == nil) and (139)) or 162)
		elseif _ >= 230 then
			_, e = (394 - _), e(b, k)
		else
			break
		end
	end
	end
end

fn_aa = function()
	return function(e)
	local _, g, d, b, c
	_ = 182
	while true do
		if _ <= 8 then
			b = false
			return b
		elseif _ >= 9 and _ <= 181 then
			d, c, _, g = e, e.FindFirstChild, 234, "Bomb"
		elseif _ == 182 then
			b = (not e)
			_ = ((b and (8)) or (35))
		elseif _ >= 183 then
			c = c(d, g)
			d = nil
			b = (c ~= d)
			return b
		else
			break
		end
	end
	end
end

fn_na = function()
	return function(i)
	local c, l, j, a, k, e, b, m, _, n
	_ = 187
	while true do
		if _ <= 3 then
			_ = ((e and (140)) or (41))
		elseif _ == 4 then
			j, c, l = j(unpack(c))
			j, c, l = iter(j, c, l)
			n, a = j(c, l)
			l = n
			_ = (((l == nil) and (16)) or (201))
		elseif _ >= 5 and _ <= 40 then
			j = false
			return j
		elseif _ >= 41 and _ <= 76 then
			n, a = j(c, l)
			l = n
			_ = (((l == nil) and (57 - _)) or (201))
		elseif _ == 77 then
			e = e(b, k)
			_ = ((e and (_ + 5)) or (80 - _))
		elseif _ >= 78 and _ <= 85 then
			k = a.FillColor
			k, b = 0.9, k.G
			e = (b > k)
			_ = (((m > k) and (3)) or (93))
		elseif _ == 86 then
			c, j, _, l = i.GetDescendants, pairs, 94, i
		elseif _ >= 87 and _ <= 93 then
			j = false
			return j
		elseif _ == 94 then
			_, c = (376 / _), pack(c(l))
		elseif _ >= 95 and _ <= 140 then
			e = true
			return e
		elseif _ == 187 then
			j, m = (not i), 174
			_ = ((j and (93)) or (86))
		elseif _ >= 188 then
			_, b, e, k = (15477 / _), a, a.IsA, "Highlight"
		else
			break
		end
	end
	end
end

fn_fd = function(up)
	return function()
	local e, a, _, g, s, n, d, o, i, r, x, t, q, w, u, l, b, v, j, c, p
	o = 50
	while true do
		if o <= 5 then
			o = (((g < q) and (69)) or (178))
		elseif o == 6 then
			o, e = (123 - o), pack(e(l))
			p, _ = x, x.FindFirstChild
		elseif o >= 7 and o <= 11 then
			a = a(s, b)
			o = ((a and (o + 191)) or (o + 69))
		elseif o == 21 then
			i, j, c = i(unpack(j))
			i, j, c = iter(i, j, c)
			t, r = i(j, c)
			c = t
			o = (((c == nil) and 183) or (201))
		elseif o >= 22 and o <= 30 then
			x = x(g, q)
			o = ((x and (264 - o)) or (69))
		elseif o == 50 then
			j, o, t = workspace, 126, "Arenas"
			c, j = j, j.FindFirstChild
		elseif o >= 51 and o <= 75 then
			u, d = a(s, b)
			b = u
			o = (((b == nil) and (80)) or (266 - o))
		elseif o == 76 then
			o = (((g > q) and (o + (-7))) or (89))
		elseif o >= 77 and o <= 85 then
			t, r = i(j, c)
			c = t
			o = (((c == nil) and (o + 103)) or (16080 / o))
		elseif o == 86 then
			o = (((v ~= v) and (122)) or (o + 132))
		elseif o >= 87 and o <= 89 then
			o = (((v <= 0) and (178 / o)) or (178))
		elseif o >= 90 and o <= 95 then
			n, l, o, e, w = 205, g, 6, tostring, 182
		elseif o >= 96 and o <= 100 then
			l, o, p = "Player", 101, _.Data
			e, p = p, p.FindFirstChild
		elseif o == 101 then
			o, p = 141, p(e, l)
		elseif o >= 102 and o <= 105 then
			a, s, b = a(s)
			a, s, b = iter(a, s, b)
			u, d = a(s, b)
			b = u
			o = (((b == nil) and (185 - o)) or (o + 92))
		elseif o >= 106 and o <= 117 then
			_ = _(p, unpack(e))
			p = _
			o = ((p and (28080 / o)) or (230))
		elseif o >= 118 and o <= 119 then
			p = p(e, l)
			o = (((w < n) and (230)) or (120))
		elseif o == 120 then
			l = _.Data
			e = l.Player
			p, e = e.Value, up[1].value
			o = (((p == e) and (253)) or (351 - o))
		elseif o == 121 then
			o, j = 21, pack(j(c))
		elseif o == 122 then
			o = (((g < q) and (69)) or (11590 / o))
		elseif o == 126 then
			j = j(c, t)
			i = (not j)
			o = ((i and (128)) or 175)
		elseif o >= 127 and o <= 140 then
			j, i = nil, nil
			return i, j
		elseif o == 141 then
			o = ((p and (120)) or (o + 90))
		elseif o == 175 then
			c, i = workspace, pairs
			j = c.Arenas
			o, j, c = 121, j.GetChildren, j
		elseif o >= 176 and o <= 178 then
			o = (((v ~= v) and (247 - o)) or (273 - o))
		elseif o == 183 then
			j, i = nil, nil
			return i, j
		elseif o >= 184 and o <= 185 then
			o = (((g > q) and (69)) or (270 - o))
		elseif o == 186 then
			o = (((v > 0) and (184)) or (86))
		elseif o >= 187 and o <= 197 then
			q, x = d, r.Slots
			g, o, x = x, 30, x.FindFirstChild
		elseif o >= 198 and o <= 201 then
			s, b, o, a = r, "Slots", (o + (-190)), r.FindFirstChild
		elseif o >= 202 and o <= 217 then
			x, a, u, d = "Right", ipairs, {}, "Left"
			o, u[1], u[2] = (o + (-97)), d, x
			s = u
		elseif o == 218 then
			o = (((v <= 0) and (122)) or (o + (-123)))
		elseif o >= 219 and o <= 230 then
			o = ((p and (23000 / o)) or (141))
		elseif o == 231 then
			g = (g + v)
			o = (((v > 0) and (76)) or (89))
		elseif o >= 232 and o <= 234 then
			g, q = 1, 4
			v = g
			o = (((q ~= q) and (16146 / o)) or (186))
		elseif o >= 235 and o <= 240 then
			o, p, l, e = (o + (-121)), _.FindFirstChild, "Data", _
		elseif o >= 241 then
			e, p = d, r
			return p, e
		else
			break
		end
	end
	end
end

fn_wc = function(up)
	return function()
	local p, v, o, k, s, r, c, u, g, _, t, m, d, l, e, i, q, b, n, x, j, y
	o = 115
	while true do
		if o <= 12 then
			o, g, v, q, _ = 159, false, d, d.FindFirstChild, "Pad"
		elseif o >= 13 and o <= 50 then
			u, d = y(s, b)
			b = u
			o = (((b == nil) and (o + 120)) or (o + 218))
		elseif o == 51 then
			o, q = 177, tick
		elseif o == 52 then
			i = i()
			c = up[1].value
			c, j = 0.3, (i - c)
			o = (((j < c) and 129) or (146))
		elseif o == 53 then
			x = x(g, q)
			o = ((x and (147)) or (161))
		elseif o >= 54 and o <= 66 then
			y, s, b = y(s)
			y, s, b = iter(y, s, b)
			u, d = y(s, b)
			b = u
			o = (((b == nil) and (176)) or (o + 120))
		elseif o == 67 then
			q = d.Pad
			v, o, l = q.Color, (o + 1), math
			e, k, l = l.abs, 1, v.R
			l = (l - k)
		elseif o == 68 then
			e = e(l)
			l = 0.01
			p = (e < l)
			o = ((p and (199)) or (254))
		elseif o == 69 then
			q = q(v)
			p, _ = nil, x.Character
			_, e, v = x.UserId, {}, (_ ~= p)
			e.player = x
			o, e.alive = (102 - o), q
			e.hasCharacter = v
			e.inArena = g
			e.lastSeen = i
			p = e
			r[_] = p
		elseif o >= 70 and o <= 74 then
			y, b = pairs, j.Slots
			s = b[t]
			s, o, b = s.GetChildren, 128, s
		elseif o == 75 then
			l = math
			k, e, l = 0.34901960784313724, l.abs, v.B
			o, l = 214, (l - k)
		elseif o >= 76 and o <= 85 then
			o = ((t and (187)) or (103))
		elseif o >= 86 and o <= 93 then
			t = "Right"
			o = (((n <= m) and (o + (-8))) or (33))
		elseif o == 94 then
			r = {}
			t = r
			up[4].value = t
			return
		elseif o == 95 then
			q = up[5].value
			g = (x ~= q)
			o = (((n < m) and (9785 / o)) or (110))
		elseif o >= 96 and o <= 102 then
			y, s, b = y(unpack(s))
			y, s, b = iter(y, s, b)
			u, d = y(s, b)
			b = u
			o = (((b == nil) and (153)) or (251))
		elseif o == 103 then
			o, t = 187, "Left"
		elseif o == 104 then
			o, x = 161, x(g, q)
		elseif o >= 105 and o <= 110 then
			o = ((g and (122 - o)) or (33))
		elseif o == 115 then
			o, i = 52, tick
		elseif o >= 116 and o <= 124 then
			x = d.alive
			o = ((x and (51)) or (151))
		elseif o >= 125 and o <= 127 then
			u, d = y(s, b)
			b = u
			o = (((b == nil) and (176)) or (186))
		elseif o == 128 then
			o, s = 99, pack(s(b))
		elseif o == 129 then
			return
		elseif o >= 130 and o <= 133 then
			r[u] = d
			x, g = r[u], false
			x.alive = g
			o = (((n >= m) and (248)) or (125))
		elseif o >= 134 and o <= 146 then
			j, o, up[1].value = up[2].value, 218, i
		elseif o == 147 then
			o, q, x = 104, "Player", d.Data
			x, g = x.FindFirstChild, x
		elseif o == 148 then
			g = true
			o = (((n <= m) and (35224 / o)) or (95))
		elseif o >= 149 and o <= 152 then
			m, n = 204, 13
			o = ((x and (20083 / o)) or (o + (-26)))
		elseif o == 153 then
			y, o, s = pairs, 66, up[4].value
		elseif o >= 154 and o <= 159 then
			q = q(v, _)
			o = ((q and (10653 / o)) or (o + 79))
		elseif o >= 160 and o <= 161 then
			o = ((x and (409 - o)) or (o + (-128)))
		elseif o == 162 then
			e = e(l)
			l = 0.01
			o, p = (41148 / o), (e < l)
		elseif o >= 163 and o <= 167 then
			y = y(s, b)
			o = ((y and (237 - o)) or (320 - o))
		elseif o >= 168 and o <= 176 then
			up[4].value = r
			return
		elseif o >= 177 and o <= 178 then
			q = q()
			o, v = 151, d.lastSeen
			q, g = 3, (q - v)
			x = (g < q)
		elseif o == 179 then
			_ = (not p)
			o = ((_ and (327 - o)) or (238))
		elseif o >= 180 and o <= 186 then
			g = r[u]
			x = (not g)
			o = ((x and (304 - o)) or (o + (-61)))
		elseif o == 187 then
			y = {}
			b, r, y = t, y, j.Slots
			y, o, s = y.FindFirstChild, 167, y
		elseif o >= 188 and o <= 199 then
			l = math
			e, k, l = l.abs, 0.34901960784313724, v.G
			o, l = (361 - o), (l - k)
		elseif o >= 200 and o <= 217 then
			e = e(l)
			o, l = (o + (-35)), 0.01
			p = (e < l)
		elseif o == 218 then
			j, c = j()
			t = (not j)
			o = ((t and (94)) or (240))
		elseif o >= 219 and o <= 238 then
			o, v, q = (307 - o), x, up[3].value
		elseif o >= 239 and o <= 247 then
			m, r, n = 187, "Left", 151
			t = (c == r)
			o = ((t and (93)) or (85))
		elseif o >= 248 and o <= 250 then
			q, n, m = d.Data, 236, 209
			g = q.Player
			x = g.Value
			g = x
			o = ((g and (95)) or (110))
		elseif o == 251 then
			o, x, g, q = 53, d.FindFirstChild, d, "Data"
		elseif o >= 252 then
			m, n = 168, 46
			o = ((p and (75)) or (433 - o))
		else
			break
		end
	end
	end
end

fn_ac = function(up)
	return function()
	local c, e, l, n, _, a, m, i, b, k, j, d
	_ = 21
	while true do
		if _ <= 17 then
			n, a = j(c, l)
			l = n
			_ = (((l == nil) and (98)) or (217 - _))
		elseif _ == 21 then
			_, i = 139, up[1].value
		elseif _ >= 22 and _ <= 59 then
			_ = ((e and (1380 / _)) or (17))
		elseif _ == 60 then
			b = table
			b, k, _, e = i, a.player, 185, b.insert
		elseif _ == 98 then
			return i
		elseif _ == 139 then
			_ = 172
			i()
			j = {}
			i, c, j = j, up[2].value, pairs
		elseif _ == 172 then
			j, c, l = j(c)
			j, c, l = iter(j, c, l)
			n, a = j(c, l)
			l = n
			_ = (((l == nil) and 98) or (200))
		elseif _ >= 173 and _ <= 185 then
			_ = (3145 / _)
			e(b, k)
		elseif _ >= 186 and _ <= 206 then
			e, d, m = a.alive, 167, 125
			_ = ((e and (407 - _)) or (253))
		elseif _ == 207 then
			e = a.hasCharacter
			_ = (((d <= m) and (23)) or (253))
		elseif _ >= 208 and _ <= 225 then
			_, e = 23, a.inArena
		elseif _ >= 226 then
			_ = ((e and (_ + (-28))) or (5819 / _))
		else
			break
		end
	end
	end
end

fn_Uc = function(up)
	return function(e, b)
	local g, c, d, _
	_ = 147
	while true do
		if _ == 147 then
			b = {value = b}
			_, c, g = 189, e.ChildAdded, fn_jf({h[1], b})
			c, d = c.Connect, c
		elseif _ == 168 then
			c(d, g)
			return
		elseif _ == 189 then
			_ = 168
			c(d, g)
			g, c = fn_kf({h[1], b}), e.ChildRemoved
			d, c = c, c.Connect
		else
			break
		end
	end
	end
end

fn_wb = function(up)
	return function()
	local b, e, c, d, _
	_ = 66
	while true do
		if _ == 32 then
			b = b(c, d)
			c, d, _, b = b, "PlayerModule", 64, b.WaitForChild
		elseif _ == 38 then
			b = b(c)
			up[2].value = b
			return
		elseif _ == 64 then
			_, b = 168, pack(b(c, d))
		elseif _ == 66 then
			_, d, e, b = 32, "PlayerScripts", require, up[1].value
			b, c = b.WaitForChild, b
		elseif _ == 168 then
			_, e = 38, e(unpack(b))
			b, c = e.GetControls, e
		else
			break
		end
	end
	end
end

fn_tb = function(up)
	return function(i)
	local k, d, _, a, c, e, l, j, g
	_ = 114
	while true do
		if _ <= 22 then
			j, c, _, k, d = up[2].value, up[4].value, 171, 127, 25
		elseif _ == 23 then
			l.Title = g
			e = _G
			e, a = "Arabic", e.SelectedLanguage
			g = (a == e)
			_ = ((g and (2806 / _)) or (188 - _))
		elseif _ >= 24 and _ <= 38 then
			j(c, l)
			_ = (((k >= g) and (78)) or (142))
		elseif _ >= 39 and _ <= 56 then
			_, g = (_ + 57), "Stopped bomb evasion system"
		elseif _ >= 57 and _ <= 77 then
			_, g = (167 - _), "بيبدأ بالهروب من اللاعبين اللي عندهم قنبلة"
		elseif _ >= 78 and _ <= 96 then
			return
		elseif _ == 97 then
			_, g = (_ + 57), "Will escape from players with bomb"
		elseif _ >= 98 and _ <= 99 then
			k = 89
			_ = ((g and (154)) or (_ + (-2)))
		elseif _ >= 100 and _ <= 106 then
			g = "تم تفعيل نظام الهروب"
			_ = (((k < d) and (157)) or (13144 / _))
		elseif _ >= 107 and _ <= 113 then
			l.Content = g
			_, g = (28702 / _), 3
			l.Duration = g
			c, j = j, j.Notify
		elseif _ == 114 then
			d, up[1].value, k = 2, i, 68
			_ = ((i and (22)) or (233))
		elseif _ >= 122 and _ <= 123 then
			_, g = 165, "توقف نظام الهروب من القنابل"
		elseif _ == 124 then
			k, d = 141, 24
			_ = ((g and (_ + 33)) or (17608 / _))
		elseif _ >= 125 and _ <= 135 then
			_, g = 23, "Evasion system disabled"
		elseif _ >= 136 and _ <= 142 then
			g = "Evasion system enabled"
			_ = (((k > d) and (22294 / _)) or (124))
		elseif _ >= 143 and _ <= 156 then
			l.Content = g
			g = 3
			l.Duration = g
			_, c, j = (_ + (-116)), j, j.Notify
		elseif _ == 157 then
			l.Title = g
			e = _G
			e, a = "Arabic", e.SelectedLanguage
			g = (a == e)
			_ = ((g and (68)) or (99))
		elseif _ >= 158 and _ <= 165 then
			_ = ((g and (278 - _)) or (56))
		elseif _ >= 166 and _ <= 203 then
			j(c)
			e, l, j = _G, {}, up[3].value
			e, a = "Arabic", e.SelectedLanguage
			g = (a == e)
			_ = ((g and (106)) or (124))
		elseif _ == 204 then
			_ = ((g and (4692 / _)) or (339 - _))
		elseif _ == 205 then
			g = "تم إيقاف نظام الهروب"
			_ = (((k <= d) and (114)) or (41820 / _))
		elseif _ >= 206 and _ <= 233 then
			j, e, l = up[3].value, _G, {}
			a, e = e.SelectedLanguage, "Arabic"
			g = (a == e)
			_ = ((g and (_ + (-28))) or (204))
		elseif _ >= 234 then
			_ = 78
			j(c, l)
		else
			break
		end
	end
	end
end

fn_Xd = function(up)
	return function(e)
	up[1].value = e
	return
	end
end

fn_Fc = function(up)
	return function(i)
	local m, j, g, d, n, e, c, l, k, a, o
	o = 59
	while true do
		if o <= 1 then
			o = ((n and (o + 152)) or (o + 157))
		elseif o >= 2 and o <= 57 then
			o = ((n and (137)) or (172))
		elseif o == 58 then
			n = n(a)
			l.Title = n
			e = _G
			e, a = "Arabic", e.SelectedLanguage
			n = (a == e)
			o = ((n and (274 - o)) or (41))
		elseif o == 59 then
			up[1].value, m, g, d, k = i, 188, 118, 144, 206
			o = ((i and (148)) or (221))
		elseif o >= 60 and o <= 68 then
			n = n(a)
			l.Title = n
			e = _G
			e, a = "Arabic", e.SelectedLanguage
			n = (a == e)
			o = ((n and (229)) or (68 / o))
		elseif o >= 69 and o <= 99 then
			n, o, j, a, l = up[4].value, (5742 / o), up[2].value, "doubleJumpDisabled", {}
		elseif o >= 100 and o <= 110 then
			j(c, l)
			o, j = (25092 / o), {value = j}
			j.value = fn_df({h[6], h[3], h[5], h[1]})
			c = j.value
		elseif o == 111 then
			o = 99
			j(c)
			j = nil
			up[6].value = j
		elseif o == 112 then
			return
		elseif o >= 113 and o <= 122 then
			o = (o + (-10))
			j(c, l)
		elseif o >= 123 and o <= 147 then
			l.Content = n
			n = 3
			l.Duration = n
			j, o, c = j.Notify, (16714 / o), j
		elseif o == 148 then
			j, m, g, a, o, n, l = up[2].value, 233, 153, "doubleJumpEnabled", (216 - o), up[4].value, {}
		elseif o >= 149 and o <= 157 then
			l.Content = n
			o, n = 102, 3
			l.Duration = n
			c, j = j, j.Notify
		elseif o == 158 then
			n = "Jump twice in the air"
			o = (((m < g) and (1)) or (24174 / o))
		elseif o >= 159 and o <= 172 then
			n = "Jump returned to normal"
			o = (((m > g) and (23564 / o)) or (o + 44))
		elseif o >= 173 and o <= 208 then
			c(l, n)
			l = up[5].value
			c, n = l.CharacterRemoving, fn_bf({h[6]})
			o, l, c = (459 - o), c, c.Connect
		elseif o >= 209 and o <= 216 then
			o, n = 41, "القفزة رجعت عادية"
		elseif o >= 217 and o <= 221 then
			j = up[6].value
			o = ((j and (51493 / o)) or (99))
		elseif o >= 222 and o <= 232 then
			o, n = (230 - o), "انط مرتين في الهواء"
		elseif o == 233 then
			j = up[6].value
			c, o, j = j, (25863 / o), j.Disconnect
		elseif o >= 234 and o <= 246 then
			c()
			l = up[5].value
			n, c = fn_cf({h[1], j}), l.CharacterAdded
			o, c, l = (51168 / o), c.Connect, c
		elseif o >= 247 then
			c(l, n)
			o = (((k >= d) and (363 - o)) or (480 - o))
		else
			break
		end
	end
	end
end

fn_x = function(up)
	return function(e)
	local b, _, c
	_ = 76
	while true do
		if _ == 66 then
			b(c)
			return
		elseif _ == 76 then
			b, _, c = up[1].value, 66, e
		else
			break
		end
	end
	end
end

fn_fb = function(up)
	return function()
	local g, e, _, d, b
	_ = 212
	while true do
		if _ <= 115 then
			e = e(b)
			_ = (((d <= g) and (116)) or (212))
		elseif _ == 116 then
			return e
		elseif _ >= 117 and _ <= 135 then
			_, b = (_ + (-55)), up[1].value
			e = b.CharacterAdded
			e, b = e.Wait, e
		elseif _ == 212 then
			g, d, b = 189, 15, up[1].value
			e = b.Character
			_ = ((e and (116)) or (135))
		else
			break
		end
	end
	end
end

fn_Cb = function(up)
	return function()
	local n, j, s, d, q, e, g, _, p, l, y, v, k, r, t, c, u, o, b, m, x, i
	o = 163
	while true do
		if o <= 2 then
			s, g, o, x, d = ipairs, "Right", (342 / o), "Left", {}
			d[1], d[2] = x, g
			b = d
		elseif o == 3 then
			o = ((e and (69)) or (88))
		elseif o >= 4 and o <= 8 then
			l = pack(l(k))
			o, p, e = 161, g.FindFirstChild, g
		elseif o == 9 then
			o = (((q < v) and (228)) or (242))
		elseif o >= 10 and o <= 23 then
			c = c(t, r)
			j = (not c)
			o = ((j and (181 - o)) or (239))
		elseif o >= 24 and o <= 42 then
			r, y = j(c, t)
			t = r
			o = (((t == nil) and (184)) or (o + 47))
		elseif o >= 43 and o <= 63 then
			g = g(q, v)
			o = ((g and (86)) or (14364 / o))
		elseif o >= 64 and o <= 69 then
			e, k = p.Data, "Player"
			o, e, l = 85, e.FindFirstChild, e
		elseif o >= 70 and o <= 79 then
			o = (((_ > 0) and (244)) or (168))
		elseif o >= 80 and o <= 81 then
			j = up[1].value
			o, j.time = 23, i
			c, r = workspace, "Arenas"
			t, c = c, c.FindFirstChild
		elseif o >= 82 and o <= 84 then
			s = s(b, u)
			o = ((s and (o + (-80))) or (3444 / o))
		elseif o == 85 then
			e = e(l, k)
			o = (((n >= m) and (156)) or (7480 / o))
		elseif o == 86 then
			v, q = 4, 1
			_ = q
			o = (((v ~= v) and (19608 / o)) or (79))
		elseif o >= 87 and o <= 88 then
			o = ((e and (137)) or (130))
		elseif o >= 89 and o <= 99 then
			o, s, u, b = 82, y.FindFirstChild, "Slots", y
		elseif o >= 100 and o <= 102 then
			e, l, o, k = p.FindFirstChild, p, (o + 116), "Data"
		elseif o == 103 then
			j, c, t = j(unpack(c))
			j, c, t = iter(j, c, t)
			r, y = j(c, t)
			t = r
			o = (((t == nil) and (184)) or (89))
		elseif o >= 104 and o <= 125 then
			o = (((q > v) and (228)) or (308 - o))
		elseif o >= 126 and o <= 130 then
			q = (q + _)
			o = (((_ > 0) and (125)) or (183))
		elseif o >= 131 and o <= 155 then
			k = p.Data
			l = k.Player
			e, l = l.Value, up[2].value
			o = (((e == l) and (215)) or (267 - o))
		elseif o == 156 then
			v, g = x, y.Slots
			o, g, q = 63, g.FindFirstChild, g
		elseif o >= 157 and o <= 160 then
			c, j = nil, up[1].value
			j.arena = c
			c = nil
			j.side = c
			j, c = nil, nil
			return j, c
		elseif o == 161 then
			p = p(e, unpack(l))
			e = p
			o = ((e and (o + (-61))) or (164 - o))
		elseif o == 163 then
			m, o, n, i = 166, 236, 154, tick
		elseif o >= 164 and o <= 170 then
			o = (((_ ~= _) and (9)) or (o + 52))
		elseif o == 171 then
			s, b, u = s(b)
			s, b, u = iter(s, b, u)
			d, x = s(b, u)
			u = d
			o = (((u == nil) and (42)) or (327 - o))
		elseif o >= 172 and o <= 183 then
			o = (((_ <= 0) and (372 - o)) or (o + 28))
		elseif o >= 184 and o <= 188 then
			c, j = nil, up[1].value
			j.arena = c
			c = nil
			j.side = c
			c, j = nil, nil
			return j, c
		elseif o >= 189 and o <= 210 then
			o = (((q < v) and (417 - o)) or (211))
		elseif o == 211 then
			o = (((_ ~= _) and (48108 / o)) or (242))
		elseif o >= 212 and o <= 213 then
			o, c = 103, pack(c(t))
		elseif o >= 214 and o <= 215 then
			e = up[1].value
			e.arena = y
			e.side = x
			l, e = x, y
			return e, l
		elseif o >= 216 and o <= 219 then
			o, e = (o + (-213)), e(l, k)
		elseif o == 220 then
			o = (((_ <= 0) and (9)) or (o + 22))
		elseif o == 221 then
			t = up[1].value
			c, j = t.side, t.arena
			return j, c
		elseif o >= 222 and o <= 228 then
			d, x = s(b, u)
			u = d
			o = (((u == nil) and (o + (-186))) or (384 - o))
		elseif o == 236 then
			i = i()
			t = up[1].value
			c = t.time
			j, c = (i - c), 0.5
			o = (((j < c) and (221)) or (80))
		elseif o >= 237 and o <= 239 then
			o, t, j = (452 - o), workspace, pairs
			c = t.Arenas
			t, c = c, c.GetChildren
		elseif o >= 240 and o <= 242 then
			o, k, l = 7, q, tostring
		elseif o >= 243 then
			o = (((q > v) and (472 - o)) or (168))
		else
			break
		end
	end
	end
end

fn_L = function(up)
	return function(i)
	local r, l, _, m, g, d, b, c, o, n, a, k, j, e
	o = 192
	while true do
		if o <= 11 then
			_, n, e, a = 21, 117, 4, 1
			b = a
			o = (((e ~= e) and (30)) or (147))
		elseif o >= 12 and o <= 28 then
			k = k(d, unpack(m))
			d = k
			o = ((d and (o + 126)) or (o + 113))
		elseif o == 29 then
			m = pack(m(g))
			d, o, k = r, 28, r.FindFirstChild
		elseif o >= 30 and o <= 33 then
			a = false
			return a
		elseif o >= 34 and o <= 42 then
			n, _ = 180, 139
			o = ((l and (144)) or (84))
		elseif o == 43 then
			o = (((a < e) and (o + (-13))) or (171))
		elseif o >= 44 and o <= 59 then
			a = (a + b)
			o = (((b > 0) and (11623 / o)) or (195))
		elseif o == 64 then
			l = (not c)
			o = (((n > _) and 99) or (64))
		elseif o >= 65 and o <= 70 then
			d = d(m, g)
			o = (((n >= _) and (9870 / o)) or (245))
		elseif o >= 71 and o <= 81 then
			o = (((b ~= b) and (o + (-49))) or (171))
		elseif o == 82 then
			o, d = (335 - o), d(m, g)
		elseif o >= 83 and o <= 84 then
			l = "Left"
			o = (((n <= _) and (154)) or (144))
		elseif o >= 85 and o <= 98 then
			o = (((b <= 0) and (43)) or (15903 / o))
		elseif o == 99 then
			o = ((l and 152) or (133))
		elseif o >= 100 and o <= 132 then
			o = (((a > e) and (o + (-101))) or (26200 / o))
		elseif o == 133 then
			r = "Left"
			l = (c == r)
			o = ((l and (o + 109)) or (167 - o))
		elseif o >= 134 and o <= 140 then
			r = r(a, e)
			a = (not r)
			o = ((a and (204)) or (11))
		elseif o >= 141 and o <= 143 then
			o = ((d and (245)) or (35673 / o))
		elseif o == 144 then
			r, o, e = j.Slots, (o + (-9)), l
			a, r = r, r.FindFirstChild
		elseif o >= 145 and o <= 147 then
			o = (((b > 0) and (131)) or (347 - o))
		elseif o == 152 then
			l = false
			return l
		elseif o >= 153 and o <= 155 then
			o, d, g, m = 70, k.FindFirstChild, "Data", k
		elseif o == 156 then
			j, c = j()
			l = (not j)
			o = ((l and 99) or 64)
		elseif o >= 157 and o <= 170 then
			o = (((a < e) and (4800 / o)) or (o + (-81)))
		elseif o >= 171 and o <= 191 then
			m, o, g = tostring, 29, a
		elseif o == 192 then
			o, _, n, j = 156, 56, 136, up[1].value
		elseif o >= 193 and o <= 195 then
			o = (((b <= 0) and (31200 / o)) or (79))
		elseif o >= 196 and o <= 199 then
			o = (((a > e) and (30)) or (195))
		elseif o == 200 then
			o = (((b ~= b) and (43)) or (93))
		elseif o >= 201 and o <= 204 then
			a = false
			return a
		elseif o >= 205 and o <= 227 then
			g = k.Data
			m = g.Player
			d = m.Value
			o = (((d == i) and (46968 / o)) or (265 - o))
		elseif o == 228 then
			d = true
			return d
		elseif o >= 229 and o <= 244 then
			o, l = 34, "Right"
		elseif o == 245 then
			g, d = "Player", k.Data
			m, o, d = d, (o + (-163)), d.FindFirstChild
		elseif o >= 246 then
			o = ((d and (206)) or (59))
		else
			break
		end
	end
	end
end

fn_xa = function()
	return function(i)
	local k, n, b, a, g, d, m, l, c, o, j, r, _, e
	o = 77
	while true do
		if o <= 22 then
			r, a, e = r(unpack(a))
			r, a, e = iter(r, a, e)
			b, k = r(a, e)
			e = b
			o = (((e == nil) and (106)) or (138))
		elseif o >= 23 and o <= 26 then
			d = d(m, g)
			o = ((d and (89)) or (o + 162))
		elseif o >= 27 and o <= 31 then
			a, o, e, r = i.GetChildren, 164, i, pairs
		elseif o == 32 then
			o = ((l and (178 - o)) or (192))
		elseif o >= 33 and o <= 49 then
			r = true
			return r
		elseif o == 50 then
			d = true
			return d
		elseif o >= 51 and o <= 75 then
			j = false
			return j
		elseif o == 77 then
			j = (not i)
			o = ((j and (75)) or (92))
		elseif o >= 78 and o <= 85 then
			b, k = r(a, e)
			e = b
			o = (((e == nil) and (106)) or (218 - o))
		elseif o == 86 then
			j = j(c, l)
			l, c, o, r = i, i.FindFirstChildOfClass, (o + 137), "Humanoid"
		elseif o >= 87 and o <= 89 then
			g, m = false, k.Anchored
			d = (m == g)
			o = (((n > _) and (188)) or (195 - o))
		elseif o >= 90 and o <= 92 then
			o, c, j, l = 86, i, i.FindFirstChild, "HumanoidRootPart"
		elseif o >= 93 and o <= 99 then
			o, l, _, n, r = 173, c.GetState, 198, 209, c
		elseif o >= 100 and o <= 106 then
			r = false
			return r
		elseif o >= 107 and o <= 121 then
			l = true
			return l
		elseif o == 122 then
			o, l = (o + (-90)), (not c)
		elseif o >= 123 and o <= 138 then
			g, o, m, d = "BasePart", (3588 / o), k, k.IsA
		elseif o >= 139 and o <= 146 then
			l = false
			return l
		elseif o >= 147 and o <= 172 then
			o, a = 22, pack(a(e))
		elseif o == 173 then
			l = l(r)
			e = Enum
			a = e.HumanoidStateType
			r = a.Physics
			o = (((l == r) and (5709 / o)) or (201 - o))
		elseif o >= 174 and o <= 191 then
			o = ((d and (388 - o)) or (47000 / o))
		elseif o == 192 then
			l, r = j.Anchored, false
			o = (((l == r) and (312 - o)) or (291 - o))
		elseif o >= 193 and o <= 200 then
			g, m = "HumanoidRootPart", k.Name
			o, d = (o + 50), (m ~= g)
		elseif o >= 201 and o <= 223 then
			c = c(l, r)
			l = (not j)
			o = ((l and (32)) or (o + (-101)))
		elseif o >= 224 then
			o = ((d and (50)) or (80))
		else
			break
		end
	end
	end
end

fn_sd = function(up)
	return function(i)
	local a, o, r, m, g, _, b, q, c, d, l, s, p, k, j
	o = 212
	while true do
		if o <= 20 then
			m, k = "Humanoid", b.Character
			d, o, k = k, 139, k.FindFirstChildOfClass
		elseif o >= 21 and o <= 22 then
			o, m = (o + 169), d
		elseif o >= 23 and o <= 39 then
			s, b = l(r, a)
			a = s
			o = (((a == nil) and (o + 58)) or (214))
		elseif o >= 40 and o <= 59 then
			o = ((m and (100 - o)) or (10080 / o))
		elseif o == 60 then
			g, o, q = up[3].value, (3960 / o), b.Character
		elseif o == 61 then
			k = b.Character
			o = (((_ > p) and (251)) or (o + (-23)))
		elseif o >= 62 and o <= 65 then
			d = d(m, g)
			m = k
			o = ((m and (22)) or (191))
		elseif o == 66 then
			o, g = (16632 / o), g(q)
			m = (not g)
		elseif o == 67 then
			q = d.Position
			g = (q - i)
			m = g.Magnitude
			o = (((m < c) and (231)) or (o + (-29)))
		elseif o >= 68 and o <= 78 then
			k, o, d = up[4].value, 119, b
		elseif o == 96 then
			return j
		elseif o == 119 then
			k = k(d)
			o = ((k and (2380 / o)) or (38))
		elseif o == 134 then
			o, r = 138, pack(r(a))
		elseif o == 138 then
			l, r, a = l(unpack(r))
			l, r, a = iter(l, r, a)
			s, b = l(r, a)
			a = s
			o = (((a == nil) and 96) or 214)
		elseif o == 139 then
			o, k = (o + (-77)), k(d, m)
			d, g = b.Character, "HumanoidRootPart"
			d, m = d.FindFirstChild, d
		elseif o >= 140 and o <= 176 then
			g, q = k.Health, 0
			m = (g <= q)
			o = (((_ < q) and (22)) or (40))
		elseif o >= 177 and o <= 191 then
			_ = 32
			o = ((m and (176)) or (40))
		elseif o == 212 then
			j, o, c, l, r = nil, 134, 15, ipairs, up[1].value
			r, a = r.GetPlayers, r
		elseif o == 214 then
			d, p, _ = up[2].value, 55, 114
			k = (b ~= d)
			o = ((k and (61)) or 251)
		elseif o >= 215 and o <= 231 then
			c, j = m, d
			o = (((_ < p) and (38)) or (61))
		elseif o == 251 then
			o = ((k and (78)) or (38))
		elseif o >= 252 then
			_, p = 114, 198
			o = ((m and (o + (-185))) or (38))
		else
			break
		end
	end
	end
end

fn_O = function()
	return function(i)
	local k, a, d, b, _, g, j, c, l, e
	_ = 30
	while true do
		if _ <= 2 then
			_, b = 190, Vector3
			b, e, d, k = j.X, b.new, j.Z, 0
		elseif _ == 30 then
			l, j = Vector3, i.Position
			l, e, a, _, c = j.X, 2, j.Y, 169, l.new
			g, a = (a + e), j.Z
		elseif _ == 108 then
			a = a(e, b, k, d)
			_ = ((a and 160) or (2))
		elseif _ == 160 then
			e = a.Position
			return e
		elseif _ == 168 then
			g = g()
			e, b = {}, i.Parent
			e[1] = b
			a = e
			g.FilterDescendantsInstances = a
			b = Enum
			e = b.RaycastFilterType
			a = e.Blacklist
			g.FilterType = a
			b, a, d, k = c, workspace, g, l
			_, a, e = 108, a.Raycast, a
		elseif _ == 169 then
			c = c(l, g, a)
			_, g = 222, Vector3
			l, a, g = g.new, (-10), 0
			e = g
		elseif _ >= 170 and _ <= 190 then
			e = pack(e(b, k, d))
			return unpack(e)
		elseif _ == 222 then
			l = l(g, a, e)
			a = RaycastParams
			_, g = 168, a.new
		else
			break
		end
	end
	end
end

fn_rb = function(up)
	return function(i)
	local x, a, d, l, j, q, k, _, t, v, p, g, o, r, u, n, s, b, w, e, c
	o = 3
	while true do
		if o <= 1 then
			l = 123
			o = ((g and (221)) or (245))
		elseif o == 2 then
			r = up[4].value
			o = ((r and (104 - o)) or (46))
		elseif o == 3 then
			k, l, c = 126, 49, up[1].value
			j = (not c)
			o = ((j and (73)) or (105))
		elseif o >= 4 and o <= 9 then
			g, d = CFrame, b.Unit
			o, x, v, g = (2106 / o), g.new, Vector3, t.Position
			q, v, p = v.new, r.X, t.Position
			_, p = p.Y, r.Z
		elseif o >= 10 and o <= 18 then
			g = up[8].value
			o = ((g and (203)) or (1))
		elseif o >= 19 and o <= 25 then
			o = ((s and (242 - o)) or (o + 161))
		elseif o == 26 then
			s, o, b = up[3].value, (4290 / o), r
		elseif o >= 27 and o <= 30 then
			a = a(s)
			o = (((w <= n) and (209)) or (18))
		elseif o == 31 then
			o, c = (6014 / o), c(t, r)
			a, t, r = "HumanoidRootPart", j.FindFirstChild, j
		elseif o >= 32 and o <= 41 then
			s, o, up[7].value, a = t.Position, (o + 106), r, up[6].value
		elseif o >= 42 and o <= 45 then
			x, l, k, w = up[10].value, 151, 212, 83
			x = (x + i)
			up[10].value = x
			g, x = 0.1, up[10].value
			o = (((x >= g) and (9702 / o)) or (756 / o))
		elseif o == 46 then
			a = up[4].value
			r = (not a)
			o = ((r and (58)) or (223))
		elseif o == 47 then
			return
		elseif o >= 48 and o <= 57 then
			x = x(g, unpack(q))
			t.CFrame = x
			x = 4
			o = (((u > x) and (o + 48)) or (2310 / o))
		elseif o == 58 then
			o, k, r, l = 127, 76, tick, 169
		elseif o >= 59 and o <= 73 then
			return
		elseif o >= 74 and o <= 75 then
			x(g, q, v)
			return
		elseif o >= 76 and o <= 80 then
			b = b(u, d)
			o, s, b = (310 - o), b.Health, 0
			a = (s > b)
		elseif o >= 81 and o <= 82 then
			o, j = (o + (-51)), j()
			r, c, t = "Humanoid", j.FindFirstChildOfClass, j
		elseif o >= 83 and o <= 87 then
			g(q, v, _)
			o = (((w <= p) and (47)) or (9483 / o))
		elseif o >= 88 and o <= 102 then
			s, o, r = up[4].value, 212, up[11].value
			r, a, s = r.GetPlayerFromCharacter, r, s.Parent
		elseif o == 103 then
			o, v = (352 - o), Vector3
			p, _, v, q = d.Z, 0, d.X, v.new
		elseif o >= 104 and o <= 108 then
			o, j = (o + (-23)), up[9].value
		elseif o == 109 then
			return
		elseif o >= 110 and o <= 127 then
			r = r()
			s = up[7].value
			a, s = (r - s), 0.2
			o = (((a >= s) and (4445 / o)) or (223))
		elseif o == 128 then
			q, g = 0.1, x.Unit
			o, x = 199, (g * q)
		elseif o >= 129 and o <= 140 then
			o, a, r = 154, up[4].value, up[2].value
		elseif o == 141 then
			a = a(s)
			up[4].value = a
			o = (((l > k) and (31443 / o)) or (o + (-138)))
		elseif o >= 142 and o <= 145 then
			r = (not t)
			o = (((l > k) and (o + (-144))) or (296 - o))
		elseif o >= 146 and o <= 151 then
			k, l = 210, 16
			o = ((r and (198 - o)) or (2))
		elseif o >= 152 and o <= 154 then
			r = r(a)
			b = t.Position
			s = (b - r)
			a = s.Unit
			b, u = a.Magnitude, 0
			s = (b == u)
			o = ((s and (25)) or (211))
		elseif o >= 155 and o <= 173 then
			s = s(b)
			a = (not s)
			o = (((l > k) and (145)) or (179))
		elseif o == 174 then
			v = v(_, p, e)
			g, o, q, _ = c.Move, (15138 / o), c, false
		elseif o == 175 then
			u = up[4].value
			d, o, b = "Humanoid", 80, u.Parent
			u, b = b, b.FindFirstChildOfClass
		elseif o >= 176 and o <= 184 then
			k, l = 219, 252
			o = ((a and (37411 / o)) or (387 - o))
		elseif o == 185 then
			o, s, a = 27, up[4].value, up[5].value
			s = s.Parent
		elseif o == 186 then
			u = 2
			b = (a * u)
			u, s = t.Position, (r + b)
			b = (s - u)
			d, u = 0.1, b.Magnitude
			o = (((u < d) and (419 - o)) or (o + (-177)))
		elseif o >= 187 and o <= 198 then
			t = t(r, a)
			r = (not c)
			o = ((r and (o + (-43))) or (145))
		elseif o == 199 then
			o, _ = (o + (-25)), Vector3
			v, p, _, e = _.new, 0, x.X, x.Z
		elseif o >= 200 and o <= 206 then
			o, g = 1, 1.5
		elseif o == 207 then
			s = s(b, u)
			a = (not s)
			o = ((a and (o + 23)) or (175))
		elseif o == 208 then
			w, o, s, n, u = 11, 207, up[4].value, 46, game
			b, s = s, s.IsDescendantOf
		elseif o == 209 then
			o = ((a and (250)) or (46))
		elseif o >= 210 and o <= 211 then
			o, s = 25, (a ~= a)
		elseif o == 212 then
			r = r(a, s)
			a = (not r)
			o = ((a and (179)) or (26))
		elseif o >= 213 and o <= 217 then
			b = Vector3
			u, s, b = 0, b.new, 1
			o, d = 236, u
		elseif o >= 218 and o <= 221 then
			x = (d * g)
			q, g = 0.1, x.Magnitude
			o = (((g < q) and (o + (-93))) or (199))
		elseif o >= 222 and o <= 229 then
			r = up[4].value
			o = ((r and (134)) or (109))
		elseif o == 230 then
			o = ((a and (209)) or (185))
		elseif o == 231 then
			x = 0
			up[10].value, g = x, up[8].value
			x = (not g)
			up[8].value = x
			o = (((l > k) and (57750 / o)) or (18))
		elseif o >= 232 and o <= 233 then
			d = 0.01
			o, b = 9, (a * d)
		elseif o == 234 then
			o, q = 55, pack(q(v, _, p))
		elseif o >= 235 and o <= 244 then
			s = s(b, u, d)
			o, a = (o + (-50)), s
		elseif o >= 245 and o <= 248 then
			g = (-1.5)
			o = (((l >= g) and (54145 / o)) or (o + (-28)))
		elseif o == 249 then
			q = q(v, _, p)
			o, x, v, g = 75, c.Move, false, c
		elseif o >= 250 then
			a = nil
			up[4].value = a
			o = (((l >= k) and (11500 / o)) or (o + (-249)))
		else
			break
		end
	end
	end
end

fn_Vd = function(up)
	return function(e)
	local b
	b = up[1].value
	b.noclipA = e
	return
	end
end

fn_uc = function(up)
	return function(i)
	local m, d, c, j, l, b, n, e, _, a
	_ = 114
	while true do
		if _ <= 15 then
			a = a(e)
			n.Title = a
			a = i
			_ = ((a and (120)) or (236))
		elseif _ >= 16 and _ <= 19 then
			_, a = 149, "Korblox disabled"
		elseif _ >= 20 and _ <= 94 then
			m, d = 120, 78
			_ = ((a and (4720 / _)) or (4700 / _))
		elseif _ == 95 then
			_ = ((a and (149)) or (17))
		elseif _ >= 96 and _ <= 108 then
			a = "تم إيقاف Korblox"
			_ = (((d > m) and (95)) or (235))
		elseif _ >= 109 and _ <= 113 then
			c(l, n)
			return
		elseif _ == 114 then
			c, up[1].value = up[2].value, i
			j = c.Character
			_ = ((j and (152)) or (180))
		elseif _ >= 115 and _ <= 120 then
			b = _G
			e, b = b.SelectedLanguage, "Arabic"
			a = (e == b)
			_ = ((a and (16200 / _)) or (20))
		elseif _ >= 121 and _ <= 123 then
			_ = 180
			c(l)
		elseif _ >= 124 and _ <= 135 then
			a = "تم تفعيل Korblox"
			_ = (((d > m) and (180)) or (155 - _))
		elseif _ >= 136 and _ <= 151 then
			_, n.Content = 109, a
			a = 2
			n.Duration = a
			c, l = c.Notify, c
		elseif _ == 152 then
			_ = ((i and (242)) or (227))
		elseif _ >= 153 and _ <= 154 then
			_ = (27720 / _)
			c(l)
		elseif _ >= 155 and _ <= 164 then
			d, m, b = 71, 69, _G
			b, e = "Arabic", b.SelectedLanguage
			a = (e == b)
			_ = ((a and (104)) or (15580 / _))
		elseif _ >= 165 and _ <= 180 then
			d, c, n, a, e, _, m = 68, up[3].value, {}, up[5].value, "notification", (_ + (-165)), 115
		elseif _ >= 181 and _ <= 227 then
			_, l, c = (_ + (-73)), j, up[6].value
		elseif _ >= 228 and _ <= 235 then
			a = "Korblox enabled"
			_ = (((d > m) and (370 - _)) or (236))
		elseif _ == 236 then
			_ = ((a and (149)) or (38704 / _))
		elseif _ >= 237 then
			_, c, l = 123, up[4].value, j
		else
			break
		end
	end
	end
end

fn_kc = function(up)
	return function(i)
	local b, j, e, o, t, g, q, c, k, n, p, m, s, _, d, a, r
	o = 136
	while true do
		if o <= 5 then
			o = (((k > 0) and (o + 167)) or (218))
		elseif o >= 6 and o <= 8 then
			p, e = 44, 205
			o = ((c and (o + 177)) or (230))
		elseif o >= 9 and o <= 11 then
			t = t(r, a)
			r = c
			o = ((r and (190)) or (47))
		elseif o == 12 then
			r = true
			t.PlatformStand = r
			a, b, s, r = i.Position, 10, 1, c.Position
			k = s
			o = (((b ~= b) and (121)) or (o + (-7)))
		elseif o >= 13 and o <= 19 then
			o = 60
			m(g)
		elseif o == 20 then
			o = (((s < b) and (121)) or (157 - o))
		elseif o >= 21 and o <= 43 then
			o = (((s < b) and (o + 78)) or (278 - o))
		elseif o >= 44 and o <= 59 then
			o = ((r and (12)) or (277 - o))
		elseif o == 60 then
			s = (s + k)
			o = (((k > 0) and (178)) or (222))
		elseif o >= 61 and o <= 84 then
			o, c = 8, i
		elseif o >= 85 and o <= 86 then
			o, m = 19, m(unpack(g))
			c.CFrame = m
			g = task
			g, m = 0.01, g.wait
		elseif o >= 87 and o <= 95 then
			s(b)
			s = false
			t.PlatformStand = s
			s = true
			return s
		elseif o >= 96 and o <= 135 then
			o, c.CFrame = (11495 / o), i
			b = task
			b, s = 0.1, b.wait
		elseif o == 136 then
			c = up[1].value
			j = c.Character
			c = j
			o = ((c and (84)) or (8))
		elseif o >= 137 and o <= 142 then
			o = (((k ~= k) and (121)) or (372 - o))
		elseif o == 143 then
			c = c(t, r)
			a, o, r, t = "Humanoid", (1287 / o), j, j.FindFirstChild
		elseif o >= 144 and o <= 172 then
			o = (((s > b) and (121)) or (390 - o))
		elseif o >= 173 and o <= 178 then
			o = (((s > b) and (121)) or (222))
		elseif o >= 179 and o <= 185 then
			t, r, o, c = j, "HumanoidRootPart", (26455 / o), j.FindFirstChild
		elseif o >= 186 and o <= 190 then
			r = t
			o = (((p < e) and (47)) or (12))
		elseif o >= 191 and o <= 217 then
			o, g = 86, pack(g(q, n, _))
		elseif o >= 218 and o <= 221 then
			o = (((k ~= k) and (43)) or (466 - o))
		elseif o == 222 then
			o = (((k <= 0) and (20)) or (o + (-85)))
		elseif o >= 223 and o <= 230 then
			c = false
			return c
		elseif o >= 231 and o <= 235 then
			m = 10
			g, d = CFrame, (s / m)
			n, g, m, _, o, q = a, r.Lerp, g.new, d, (50995 / o), r
		elseif o >= 236 then
			o = (((k <= 0) and (291 - o)) or (235))
		else
			break
		end
	end
	end
end

fn_ma = function(up)
	return function()
	local c, s, b, n, j, a, l, q, d, e, r, m, t, u, g, _, o, i
	o = 219
	while true do
		if o <= 14 then
			o = ((c and (207)) or (133 - o))
		elseif o >= 15 and o <= 19 then
			d = d(m, g)
			o = (((e >= l) and (o + 200)) or (43))
		elseif o >= 20 and o <= 24 then
			m, e, l = up[1].value, 232, 169
			d = (u ~= m)
			o = ((d and (69)) or (211))
		elseif o == 25 then
			r, a, s = r(unpack(a))
			r, a, s = iter(r, a, s)
			b, u = r(a, s)
			s = b
			o = (((s == nil) and (14)) or (500 / o))
		elseif o >= 26 and o <= 42 then
			q, _ = j.Position, d.HumanoidRootPart
			n = _.Position
			g = (q - n)
			m = g.Magnitude
			o = (((m < t) and (228 - o)) or (225 - o))
		elseif o == 43 then
			o = ((d and (195)) or (o + 71))
		elseif o >= 44 and o <= 58 then
			o, j = (13456 / o), j(c, t)
		elseif o >= 59 and o <= 69 then
			d = u.Character
			o = (((e >= l) and (14559 / o)) or (14283 / o))
		elseif o >= 70 and o <= 93 then
			r, c = math, nil
			o, t, r, a = (17010 / o), r.huge, ipairs, up[2].value
			s, a = a, a.GetPlayers
		elseif o == 94 then
			g, o, d = "HumanoidRootPart", (113 - o), u.Character
			d, m = d.FindFirstChild, d
		elseif o == 95 then
			o, d = (209 - o), d(m, g)
		elseif o >= 96 and o <= 115 then
			o = ((d and (o + 122)) or (191))
		elseif o == 116 then
			c = false
			return c
		elseif o >= 117 and o <= 119 then
			r = false
			return r
		elseif o >= 120 and o <= 190 then
			o, j, c, t = 58, i.FindFirstChild, i, "HumanoidRootPart"
		elseif o == 191 then
			b, u = r(a, s)
			s = b
			o = (((s == nil) and (14)) or (20))
		elseif o >= 192 and o <= 194 then
			c, o, t = d, 191, m
		elseif o == 195 then
			o, g, d = (290 - o), "Humanoid", u.Character
			d, m = d.FindFirstChild, d
		elseif o >= 196 and o <= 207 then
			b = c.HumanoidRootPart
			o, b, s = 231, j.Position, b.Position
			a = (s - b)
			s, r = CFrame, a.Unit
			u, a = c.HumanoidRootPart, s.new
			b, d = u.Position, 3
			u = (r * d)
			b, s = c.HumanoidRootPart, (b - u)
			b = b.Position
		elseif o >= 208 and o <= 210 then
			o, a = (5250 / o), pack(a(s))
		elseif o == 211 then
			l, e = 155, 108
			o = ((d and (19834 / o)) or (254 - o))
		elseif o == 219 then
			j = up[1].value
			i = j.Character
			j = i
			o = ((j and (188)) or (232))
		elseif o >= 220 and o <= 231 then
			a = a(s, b)
			j.CFrame = a
			a = true
			return a
		elseif o == 232 then
			c = (not j)
			o = ((c and (o + (-116))) or (18792 / o))
		elseif o >= 233 then
			d = u.Character
			g = d.Humanoid
			m, g = g.Health, 0
			o = (((m > g) and (8024 / o)) or (o + (-45)))
		else
			break
		end
	end
	end
end

fn_zb = function(up)
	return function(i)
	local d, j, n, e, a, k, o, m, l, g, c
	o = 72
	while true do
		if o <= 2 then
			n = "Invisible circle hidden"
			o = (((m < g) and (o + 190)) or (49))
		elseif o >= 3 and o <= 5 then
			l.Content = n
			o, n = (198 - o), 3
			l.Duration = n
			j, c = j.Notify, j
		elseif o >= 6 and o <= 48 then
			o = 146
			j()
		elseif o == 49 then
			l.Content = n
			n = 2
			o, l.Duration = (2597 / o), n
			c, j = j, j.Notify
		elseif o >= 50 and o <= 53 then
			j(c, l)
			o = (((k <= n) and (o + 138)) or (230))
		elseif o >= 54 and o <= 60 then
			o = ((n and (5)) or (156 - o))
		elseif o == 72 then
			up[1].value = i
			o = ((i and (170)) or (101))
		elseif o >= 73 and o <= 78 then
			j(c)
			j = nil
			up[7].value, j = j, nil
			up[6].value = j
			o = (((k < d) and (101)) or (6708 / o))
		elseif o >= 79 and o <= 86 then
			k, l, n, o, j, a = 77, {}, up[8].value, 232, up[4].value, "notification"
		elseif o >= 87 and o <= 96 then
			o, n = 5, "Invisible circle appeared - click to enable"
		elseif o >= 97 and o <= 101 then
			j, k, d = up[3].value, 199, 81
			o = ((j and (243)) or (247 - o))
		elseif o >= 102 and o <= 146 then
			g, j, m = 28, up[7].value, 120
			o = ((j and (o + 45)) or (o + (-60)))
		elseif o >= 147 and o <= 153 then
			n = n(a)
			l.Title = n
			e = _G
			a, e = e.SelectedLanguage, "Arabic"
			n = (a == e)
			o = ((n and (175)) or (60))
		elseif o >= 154 and o <= 174 then
			d, o, k, j = 110, (392 - o), 3, up[2].value
		elseif o >= 175 and o <= 187 then
			n = "ظهرت دائرة الاختفاء - اضغط عليها للتشغيل"
			o = (((k >= d) and (o + (-103))) or (235 - o))
		elseif o == 188 then
			o = ((n and (o + (-139))) or (376 / o))
		elseif o >= 189 and o <= 191 then
			o, j = 78, up[7].value
			c, j = j, j.Destroy
		elseif o == 192 then
			o, n = (o + (-4)), "تم إخفاء دائرة الاختفاء"
		elseif o == 193 then
			o = 230
			j(c, l)
		elseif o >= 194 and o <= 229 then
			j()
			j, a, l, o, n = up[4].value, "notification", {}, (33966 / o), up[8].value
		elseif o == 230 then
			return
		elseif o >= 231 and o <= 232 then
			n = n(a)
			l.Title = n
			e = _G
			e, a = "Arabic", e.SelectedLanguage
			n = (a == e)
			o = ((n and (424 - o)) or (o + (-44)))
		elseif o >= 233 then
			o, j = (o + (-234)), up[5].value
		else
			break
		end
	end
	end
end

fn_pa = function(up)
	return function(i)
	local c, _, e, g, a, d, j
	_ = 29
	while true do
		if _ == 29 then
			e, a, d, c = 101, 109, "Dark", {}
			c["داكن 🌙"] = d
			d = "Light"
			c["فاتح ☀️"] = d
			d = "Rose"
			c["وردي 🌸"] = d
			d = "Plant"
			c["نباتي 🌿"] = d
			d = "Red"
			c["أحمر 🔴"] = d
			d = "Indigo"
			c["نيلي 🔵"] = d
			d = "Sky"
			c["سماء ☁️"] = d
			d = "Violet"
			c["بنفسجي 🟣"] = d
			d = "Emerald"
			c["زمردي 💚"] = d
			d = "Midnight"
			c["منتصف الليل 🌙"] = d
			d = "Crimson"
			c["قرمزي 🩸"] = d
			j, c = c, up[1].value
			g = j[i]
			_ = ((g and (102)) or (56))
		elseif _ == 56 then
			g = "Dark"
			_ = (((a > e) and (102)) or (56))
		elseif _ >= 57 and _ <= 102 then
			d, _, c = c, (_ + 113), c.SetTheme
		elseif _ >= 103 then
			c(d, g)
			return
		else
			break
		end
	end
	end
end

fn_wa = function(up)
	return function(e)
	local b, c, _
	_ = 115
	while true do
		if _ == 54 then
			b(c)
			return
		elseif _ == 115 then
			e = {value = e}
			_, e[2] = 54, e
			b, c = up[1].value, fn_me({a[2], e})
		else
			break
		end
	end
	end
end

fn_T = function(up)
	return function(i)
	local l, d, j, k, e, c, _, a, g
	_ = 90
	while true do
		if _ <= 19 then
			l.Content = g
			g = 2
			l.Duration = g
			c, _, j = j, (341 / _), j.Notify
		elseif _ == 20 then
			g = g(a)
			l.Title = g
			e = _G
			a, e = e.SelectedLanguage, "Arabic"
			g = (a == e)
			_ = ((g and (245)) or (4500 / _))
		elseif _ >= 21 and _ <= 26 then
			_ = (267 - _)
			j(c, l)
		elseif _ >= 27 and _ <= 31 then
			_ = (7471 / _)
			j(c, l)
		elseif _ >= 32 and _ <= 66 then
			k, d = 196, 230
			_ = ((g and (11)) or (230))
		elseif _ == 67 then
			_, g = (227 - _), "Auto Ready disabled"
		elseif _ >= 68 and _ <= 71 then
			_, j = 201, up[3].value
			c, j = j, j.Disconnect
		elseif _ >= 72 and _ <= 89 then
			l, _, k, g, a, d, j = {}, 20, 172, up[5].value, "notification", 241, up[4].value
		elseif _ == 90 then
			up[1].value = i
			_ = ((i and (208)) or (218))
		elseif _ == 98 then
			j()
			_, a, j, l, g = (242 - _), "notification", up[4].value, {}, up[5].value
		elseif _ >= 99 and _ <= 123 then
			g = "Auto Ready مفعل"
			_ = (((k > d) and (57)) or (71))
		elseif _ >= 124 and _ <= 159 then
			g = g(a)
			l.Title = g
			e = _G
			e, a = "Arabic", e.SelectedLanguage
			g = (a == e)
			_ = ((g and (123)) or (57))
		elseif _ == 160 then
			l.Content = g
			g = 2
			l.Duration = g
			j, _, c = j.Notify, 26, j
		elseif _ >= 161 and _ <= 201 then
			j(c)
			j = nil
			_, up[3].value = 83, j
		elseif _ >= 202 and _ <= 208 then
			d, j, _, k = 202, up[2].value, 98, 236
		elseif _ >= 209 and _ <= 218 then
			j = up[3].value
			_ = ((j and (15478 / _)) or (83))
		elseif _ >= 219 and _ <= 225 then
			_ = ((g and (160)) or (67))
		elseif _ >= 226 and _ <= 240 then
			g = "Auto Ready enabled"
			_ = (((k < d) and (11)) or (_ + (-5)))
		elseif _ == 241 then
			return
		elseif _ >= 242 then
			g = "Auto Ready متوقف"
			_ = (((k >= d) and (486 - _)) or (225))
		else
			break
		end
	end
	end
end

fn_X = function(up)
	return function()
	local g, c, j, d, b, _, i, e
	_ = 215
	while true do
		if _ <= 5 then
			_ = ((j and (_ + 250)) or (66))
		elseif _ == 57 then
			e, b = 179, 108
			_ = ((j and (71)) or (5))
		elseif _ == 58 then
			_ = ((j and 188) or (57))
		elseif _ >= 59 and _ <= 66 then
			j = false
			return j
		elseif _ >= 67 and _ <= 71 then
			c = i.TBDUI
			d, j = "Scorebar", c.Main
			_, j, c = 221, j.FindFirstChild, j
		elseif _ >= 72 and _ <= 126 then
			_, j = (184 - _), j(c, d)
		elseif _ == 128 then
			_, j = 57, j(c, d)
		elseif _ == 188 then
			d, j = "Main", i.TBDUI
			c, _, j = j, 128, j.FindFirstChild
		elseif _ >= 189 and _ <= 214 then
			c, d, _, j = i, "TBDUI", 126, i.FindFirstChild
		elseif _ == 215 then
			c, i = "PlayerGui", up[1].value
			j, _, i = i, 250, i.FindFirstChild
		elseif _ >= 216 and _ <= 221 then
			j = j(c, d)
			_ = (((e >= b) and (_ + (-216))) or (188))
		elseif _ == 250 then
			i = i(j, c)
			j = i
			_ = ((j and (214)) or 58)
		elseif _ >= 251 then
			g = i.TBDUI
			d = g.Main
			c = d.Scorebar
			j = c.Visible
			return j
		else
			break
		end
	end
	end
end

fn_Ba = function(up)
	return function()
	local x, c, t, j, k, y, A, q, m, s, e, f, r, v, i, n, g, _, p, a, l, o, u, d, w
	o = 249
	while true do
		if o <= 2 then
			d = (not t)
			o = ((d and (200 / o)) or (o + 38))
		elseif o >= 3 and o <= 7 then
			o, v = 78, v(_, p)
		elseif o >= 8 and o <= 9 then
			c, t = "Right", u
			o = (((a <= f) and (168 - o)) or (207))
		elseif o >= 10 and o <= 14 then
			o, _ = 175, pack(_(p))
			v, q = q, q.FindFirstChild
		elseif o == 15 then
			o = ((v and (o + 137)) or (93 - o))
		elseif o >= 16 and o <= 20 then
			o, v = 101, v(_, p)
		elseif o >= 21 and o <= 23 then
			c = {}
			y, j, t, c = workspace, c, nil, nil
			r = y.Arenas
			o = ((r and (116 - o)) or (o + 212))
		elseif o >= 24 and o <= 28 then
			d = (d + g)
			o = (((g > 0) and (o + 7)) or (166))
		elseif o >= 29 and o <= 33 then
			v, p = q.Data, "Player"
			_, o, v = v, (50 - o), v.FindFirstChild
		elseif o == 34 then
			p(e, l)
			o = (((n <= m) and (4624 / o)) or (37))
		elseif o == 35 then
			o = (((d > x) and (o + (-33))) or (5810 / o))
		elseif o == 36 then
			o = (((g > 0) and (o + 180)) or (253))
		elseif o == 37 then
			x = (x + q)
			o = (((q > 0) and (193)) or (279 - o))
		elseif o >= 38 and o <= 43 then
			m, n = 12, 46
			o = ((d and (7320 / o)) or (6360 / o))
		elseif o == 44 then
			p = q.Data
			_ = p.Player
			_, v = up[2].value, _.Value
			o = (((v == _) and (239)) or (72 - o))
		elseif o >= 45 and o <= 46 then
			o = (((g <= 0) and (o + 118)) or (253 - o))
		elseif o >= 47 and o <= 49 then
			d = d(x, g)
			o = ((d and (11417 / o)) or (98 / o))
		elseif o >= 50 and o <= 51 then
			d = "Left"
			o = (((k >= w) and (99)) or (o + 153))
		elseif o == 52 then
			o = (((d < x) and (104 / o)) or (o + 67))
		elseif o >= 53 and o <= 58 then
			o = (((d < x) and (o + 102)) or (o + 6))
		elseif o == 59 then
			o = (((q <= 0) and (o + 90)) or (131))
		elseif o == 60 then
			d = (d + g)
			o = (((g > 0) and (73)) or (o + 80))
		elseif o == 61 then
			o = (((g <= 0) and (o + 48)) or (74))
		elseif o >= 62 and o <= 63 then
			o = (((g ~= g) and (10017 / o)) or (207))
		elseif o == 64 then
			x = "Arena5ICED"
			d = (A == x)
			o = (((k <= w) and (175 - o)) or (o + 88))
		elseif o >= 65 and o <= 68 then
			o = (((d > x) and (o + (-66))) or (o + 22))
		elseif o == 69 then
			o = (((q ~= q) and (16215 / o)) or (131))
		elseif o >= 70 and o <= 73 then
			o = (((d > x) and (o + 86)) or (140))
		elseif o == 74 then
			v = u.Slots
			q, _, o, p = v.Left, tostring, 10, d
		elseif o >= 75 and o <= 77 then
			q = q(v, unpack(_))
			v = q
			o = ((v and (11628 / o)) or (1140 / o))
		elseif o == 78 then
			o = ((v and (85)) or (60))
		elseif o >= 79 and o <= 81 then
			v = v(_, p)
			o = (((n > m) and (15)) or (8991 / o))
		elseif o == 82 then
			d = d(x, g)
			o = ((d and (128)) or (194 - o))
		elseif o >= 83 and o <= 85 then
			p = q.Data
			_ = p.Player
			_, v = up[2].value, _.Value
			o = (((v == _) and (9)) or (145 - o))
		elseif o >= 86 and o <= 89 then
			o = (((x > g) and (235)) or (148))
		elseif o == 90 then
			o = (((g ~= g) and (9810 / o)) or (61))
		elseif o == 91 then
			x, w, k, g = 1, 122, 148, 4
			q = x
			o = (((g ~= g) and (235)) or (21567 / o))
		elseif o == 92 then
			x = x(g, q)
			o = ((x and (o + (-1))) or (21620 / o))
		elseif o == 93 then
			r, w, s, k = pairs, 208, workspace, 180
			y = s.Arenas
			o, s, y = 179, y, y.GetChildren
		elseif o >= 94 and o <= 99 then
			e = up[2].value
			p = (_ ~= e)
			o = (((a > f) and (9801 / o)) or (150))
		elseif o == 100 then
			o, g, d = 182, "Right", u.Slots
			x, d = d, d.FindFirstChild
		elseif o >= 101 and o <= 102 then
			o = ((v and (44)) or (o + (-73)))
		elseif o == 103 then
			o, _ = 76, pack(_(p))
			v, q = q, q.FindFirstChild
		elseif o >= 104 and o <= 105 then
			e, o, p, _ = "Data", 176, v, v.FindFirstChild
		elseif o >= 106 and o <= 109 then
			o = (((d < x) and (2)) or (8066 / o))
		elseif o == 110 then
			x = "Left"
			d = (c == x)
			o = ((d and (o + 12)) or (14960 / o))
		elseif o == 111 then
			o = ((d and (o + 1)) or (238))
		elseif o == 112 then
			A, u = r(y, s)
			s = A
			o = (((s == nil) and (235)) or (130))
		elseif o >= 113 and o <= 118 then
			o = (((g > 0) and (o + (-48))) or (10440 / o))
		elseif o == 119 then
			o = (((g ~= g) and (o + (-117))) or (8806 / o))
		elseif o >= 120 and o <= 122 then
			d = "Right"
			o = (((n >= m) and (136)) or (131))
		elseif o == 123 then
			o = (((x < g) and (235)) or (o + (-54)))
		elseif o >= 124 and o <= 125 then
			e = table
			l, o, e, p = _, 34, j, e.insert
		elseif o >= 126 and o <= 128 then
			d, g = u.Slots, "Left"
			x, o, d = d, 49, d.FindFirstChild
		elseif o >= 129 and o <= 130 then
			f, x, a = 189, "Arena5", 77
			d = (A == x)
			o = ((d and (111)) or (o + (-66)))
		elseif o == 131 then
			_ = t.Slots
			v, e, o, p = _[d], x, (316 - o), tostring
		elseif o >= 132 and o <= 136 then
			w, k = 233, 144
			o = ((d and (203)) or (50))
		elseif o >= 137 and o <= 139 then
			o = ((d and (110)) or (112))
		elseif o == 140 then
			o = (((g <= 0) and (57)) or (63))
		elseif o >= 141 and o <= 147 then
			_ = _(p, e)
			o = (((k <= w) and (99)) or (243))
		elseif o == 148 then
			o = (((q ~= q) and (149)) or (o + (-89)))
		elseif o == 149 then
			o = (((x < g) and (235)) or (131))
		elseif o == 150 then
			m, n = 179, 220
			o = ((p and (275 - o)) or (187 - o))
		elseif o >= 151 and o <= 152 then
			v, o, p = q.Data, 7, "Player"
			_, v = v, v.FindFirstChild
		elseif o == 153 then
			_, p, o, v = q, "Data", 81, q.FindFirstChild
		elseif o >= 154 and o <= 159 then
			f, d, m, a, n = 77, c, 85, 1, 224
			o = ((d and (190)) or (138))
		elseif o >= 160 and o <= 164 then
			o = (((d < x) and (159)) or (33948 / o))
		elseif o >= 165 and o <= 166 then
			o = (((g <= 0) and (52)) or (119))
		elseif o >= 167 and o <= 175 then
			q = q(v, unpack(_))
			v = q
			o = ((v and (202)) or (o + 43))
		elseif o >= 176 and o <= 178 then
			o, _ = 191, _(p, e)
		elseif o == 179 then
			o, y = (o + 31), pack(y(s))
		elseif o >= 180 and o <= 182 then
			o, d = (7280 / o), d(x, g)
		elseif o >= 183 and o <= 184 then
			d, x = 1, 4
			g = d
			o = (((x ~= x) and (159)) or (219 - o))
		elseif o == 185 then
			p = pack(p(e))
			_, o, v = v, (o + 47), v.FindFirstChild
		elseif o >= 186 and o <= 190 then
			o, d = 138, t
		elseif o == 191 then
			o = ((_ and (o + 50)) or (243))
		elseif o >= 192 and o <= 193 then
			o = (((x > g) and (235)) or (242))
		elseif o >= 194 and o <= 195 then
			t = up[1].value
			j, c = t.enemies, t.arena
			return j, c
		elseif o >= 196 and o <= 202 then
			v, o, p, _ = q.FindFirstChild, 204, "Data", q
		elseif o == 203 then
			x, q = t.Slots, d
			g, o, x = x, (o + (-111)), x.FindFirstChild
		elseif o >= 204 and o <= 206 then
			o, v = (422 - o), v(_, p)
		elseif o == 207 then
			o, v = (310 - o), u.Slots
			q, p, _ = v.Right, d, tostring
		elseif o >= 208 and o <= 210 then
			r, y, s = r(unpack(y))
			r, y, s = iter(r, y, s)
			A, u = r(y, s)
			s = A
			o = (((s == nil) and (235)) or (130))
		elseif o >= 211 and o <= 216 then
			o = (((d > x) and (159)) or (253))
		elseif o >= 217 and o <= 229 then
			o = ((v and (30)) or (101))
		elseif o == 230 then
			e = v.Data
			p = e.Player
			_ = p.Value
			p = _
			o = ((p and (99)) or (150))
		elseif o >= 231 and o <= 232 then
			v = v(_, unpack(p))
			_ = v
			o = ((_ and (105)) or (423 - o))
		elseif o == 233 then
			d, x = 1, 4
			g = d
			o = (((x ~= x) and (o + (-231))) or (27028 / o))
		elseif o >= 234 and o <= 235 then
			r = up[1].value
			r.enemies = j
			r.arena = t
			r.time = i
			y, r = t, j
			return r, y
		elseif o >= 236 and o <= 237 then
			o = (((q > 0) and (20382 / o)) or (148))
		elseif o == 238 then
			x, o, d, g = u, 82, u.FindFirstChild, "Slots"
		elseif o == 239 then
			o, c, t = 2, "Left", u
		elseif o >= 240 and o <= 241 then
			o, e, _ = 147, "Player", v.Data
			_, p = _.FindFirstChild, _
		elseif o == 242 then
			o = (((q <= 0) and (o + (-119))) or (69))
		elseif o == 243 then
			o = ((_ and (230)) or (37))
		elseif o == 249 then
			o, i = 250, tick
		elseif o == 250 then
			i = i()
			t = up[1].value
			c = t.time
			c, j = 0.1, (i - c)
			o = (((j < c) and (195)) or (23))
		elseif o >= 251 then
			o = (((g ~= g) and (o + (-89))) or (o + (-207)))
		else
			break
		end
	end
	end
end

fn_cd = function()
	return function(i, j)
	local v, e, b, w, r, o, d, m, u, q, s, _, g, a, k, t, c, p
	o = 50
	while true do
		if o <= 5 then
			_ = _(p)
			p = 0.01
			o, v = (38 - o), (_ < p)
		elseif o >= 6 and o <= 8 then
			o = (((b < u) and (o + 135)) or (158))
		elseif o == 9 then
			v, o, g = "Player", (124 - o), m.Data
			q, g = g, g.FindFirstChild
		elseif o == 10 then
			c, t, r = c(t)
			c, t, r = iter(c, t, r)
			a, s = c(t, r)
			r = a
			o = (((r == nil) and (o + 96)) or (164))
		elseif o >= 11 and o <= 16 then
			o = (((d ~= d) and (19 - o)) or (48))
		elseif o == 17 then
			_ = _(p)
			p = 0.01
			v = (_ < p)
			o = (((k >= e) and (108 - o)) or (152))
		elseif o >= 18 and o <= 23 then
			c = (not j)
			o = (((k < w) and (246 - o)) or (o + 0))
		elseif o >= 24 and o <= 41 then
			o = ((v and (6666 / o)) or (110 - o))
		elseif o == 42 then
			o = (((b < u) and (6006 / o)) or (146))
		elseif o == 43 then
			p = math
			e, p, _ = 0.34901960784313724, q.B, p.abs
			o, p = (o + (-38)), (p - e)
		elseif o >= 44 and o <= 48 then
			o = (((d <= 0) and (56 - o)) or (o + 110))
		elseif o == 50 then
			w, k, c = 132, 115, (not i)
			o = ((c and (223)) or (23))
		elseif o >= 51 and o <= 77 then
			v = true
			return v
		elseif o >= 78 and o <= 79 then
			m = m(g, unpack(q))
			g = m
			o = ((g and (o + 2)) or (16068 / o))
		elseif o == 80 then
			o, g, q, v = (14240 / o), m.FindFirstChild, m, "Data"
		elseif o == 81 then
			b, a, o, s, c = "Right", {}, 10, "Left", pairs
			a[1], a[2] = s, b
			t = a
		elseif o >= 82 and o <= 85 then
			c = c(t, r)
			o = ((c and (163 - o)) or (106))
		elseif o == 86 then
			b = (b + d)
			o = (((d > 0) and (o + 138)) or (252))
		elseif o >= 87 and o <= 95 then
			o = ((v and (43)) or (33))
		elseif o == 96 then
			v = m.Data
			q = v.Player
			g = q.Value
			o = (((g == i) and (186)) or (86))
		elseif o >= 97 and o <= 106 then
			c = false
			return c
		elseif o >= 107 and o <= 115 then
			o, g = 179, g(q, v)
		elseif o >= 116 and o <= 134 then
			u, b = 4, 1
			d = b
			o = (((u ~= u) and (143)) or (248))
		elseif o >= 135 and o <= 142 then
			q = pack(q(v))
			g, o, m = m, (213 - o), m.FindFirstChild
		elseif o == 143 then
			a, s = c(t, r)
			r = a
			o = (((r == nil) and (249 - o)) or (164))
		elseif o >= 144 and o <= 146 then
			o = (((d ~= d) and (289 - o)) or (158))
		elseif o >= 147 and o <= 148 then
			t, r, o, c = j, "Slots", (230 - o), j.FindFirstChild
		elseif o >= 149 and o <= 152 then
			c = false
			return c
		elseif o >= 153 and o <= 158 then
			o, g = 135, j.Slots
			q, m, v = tostring, g[s], b
		elseif o >= 159 and o <= 164 then
			o, b, d = 235, j.Slots, s
			u, b = b, b.FindFirstChild
		elseif o >= 165 and o <= 166 then
			g = true
			return g
		elseif o >= 167 and o <= 177 then
			p = math
			o, _, p, e = 17, p.abs, q.G, 0.34901960784313724
			p = (p - e)
		elseif o == 178 then
			o, g = 206, g(q, v)
		elseif o == 179 then
			o = ((g and (o + (-83))) or (265 - o))
		elseif o >= 180 and o <= 185 then
			_ = _(p)
			p = 0.01
			v = (_ < p)
			o = ((v and (168)) or (16835 / o))
		elseif o == 186 then
			o, v, k, g, q = (403 - o), "Pad", 104, m.FindFirstChild, m
		elseif o >= 187 and o <= 205 then
			v = false
			return v
		elseif o >= 206 and o <= 215 then
			o = ((g and (215 - o)) or (o + (-27)))
		elseif o == 216 then
			o, g = (o + (-31)), m.Pad
			q, p = g.Color, math
			_, e, p = p.abs, 1, q.R
			p = (p - e)
		elseif o >= 217 and o <= 222 then
			g = g(q, v)
			o = ((g and (216)) or (36022 / o))
		elseif o == 223 then
			o = ((c and (152)) or (148))
		elseif o >= 224 and o <= 234 then
			o = (((b > u) and (o + (-81))) or (252))
		elseif o == 235 then
			b = b(u, d)
			o = ((b and (27730 / o)) or (143))
		elseif o >= 236 and o <= 238 then
			o = (((b > u) and (o + (-95))) or (11))
		elseif o >= 239 and o <= 248 then
			o = (((d > 0) and (238)) or (o + (-237)))
		elseif o >= 249 then
			o = (((d <= 0) and (10584 / o)) or (398 - o))
		else
			break
		end
	end
	end
end

fn_xc = function()
	return function(i)
	local _, c, j, b, e, g, d
	_ = 61
	while true do
		if _ <= 1 then
			_ = ((j and (64 / _)) or (76 - _))
		elseif _ >= 2 and _ <= 56 then
			j = j(c, d)
			_ = (((e > b) and (8 / _)) or (64))
		elseif _ == 57 then
			j, d = i.Character, "Humanoid"
			j, _, c = j.FindFirstChild, 8, j
		elseif _ == 61 then
			e, j, b = 191, i, 161
			_ = ((j and (140)) or (129))
		elseif _ >= 62 and _ <= 64 then
			g = i.Character
			d = g.Humanoid
			d, c = 0, d.Health
			j = (c > d)
			return j
		elseif _ >= 65 and _ <= 75 then
			j = false
			return j
		elseif _ >= 76 and _ <= 129 then
			_ = ((j and (7353 / _)) or (1))
		elseif _ >= 130 then
			_, j = 129, i.Character
		else
			break
		end
	end
	end
end

fn_Bb = function(up)
	return function()
	local n, j, l, i, a, c, e, b, _, d, k
	_ = 9
	while true do
		if _ == 9 then
			j = up[1].value
			i = j.Character
			_ = ((i and (99)) or (63))
		elseif _ >= 10 and _ <= 39 then
			j, c = nil, nil
			return j, c
		elseif _ >= 40 and _ <= 62 then
			b, k, _, d = e.IsA, e, (183 - _), "Tool"
		elseif _ >= 63 and _ <= 64 then
			c = workspace
			j = c.Characters
			_ = ((j and (8064 / _)) or (2457 / _))
		elseif _ == 65 then
			c, l, n = c(unpack(l))
			c, l, n = iter(c, l, n)
			a, e = c(l, n)
			n = a
			_ = (((n == nil) and (128 - _)) or (_ + (-5)))
		elseif _ >= 66 and _ <= 72 then
			n, l = j, c
			return l, n
		elseif _ >= 73 and _ <= 101 then
			c, l, _, j = i, "Bomb", (303 - _), i.FindFirstChild
		elseif _ == 102 then
			c = c(l, n)
			_ = ((c and (_ + (-30))) or (39))
		elseif _ >= 103 and _ <= 107 then
			j = j(c, l)
			_ = ((j and (169)) or (39))
		elseif _ >= 108 and _ <= 123 then
			b = b(k, d)
			_ = ((b and (_ + 72)) or (356 - _))
		elseif _ >= 124 and _ <= 144 then
			_, c = 107, workspace
			l, j = up[1].value, c.Characters
			c, j, l = j, j.FindFirstChild, l.Name
		elseif _ == 145 then
			n, l, _, c = i, i.GetChildren, 211, pairs
		elseif _ >= 146 and _ <= 153 then
			k, b = i, e
			return b, k
		elseif _ >= 154 and _ <= 157 then
			c = c(l, n)
			_ = ((c and (302 - _)) or (9891 / _))
		elseif _ >= 158 and _ <= 161 then
			c, l = j, i
			return c, l
		elseif _ >= 162 and _ <= 168 then
			l, n, _, c = i, "Humanoid", (25905 / _), i.FindFirstChild
		elseif _ == 169 then
			l, n, _, c = j, "Bomb", 102, j.FindFirstChild
		elseif _ >= 170 and _ <= 195 then
			k, d = e.Name, "Bomb"
			_, b = 233, (k == d)
		elseif _ >= 196 and _ <= 210 then
			j = j(c, l)
			_ = ((j and (161)) or (165))
		elseif _ == 211 then
			_, l = 65, pack(l(n))
		elseif _ >= 212 and _ <= 220 then
			a, e = c(l, n)
			n = a
			_ = (((n == nil) and (63)) or (60))
		elseif _ >= 221 then
			_ = ((b and (386 - _)) or (453 - _))
		else
			break
		end
	end
	end
end

fn_Sb = function()
	return function(i)
	local e, b, o, c, a, _, p, j, l, k, g, d
	o = 238
	while true do
		if o <= 20 then
			b = true
			return b
		elseif o == 21 then
			o, l = 218, pack(l(p))
		elseif o >= 22 and o <= 49 then
			j = j(c, l)
			o = ((j and (o + 77)) or (170))
		elseif o == 50 then
			d, o, k, b = "Tool", 197, e, e.IsA
		elseif o >= 51 and o <= 99 then
			o = ((b and (1476 / o)) or (153))
		elseif o == 100 then
			c = true
			return c
		elseif o >= 101 and o <= 152 then
			j = false
			return j
		elseif o == 153 then
			a, e = c(l, p)
			p = a
			o = (((p == nil) and (o + (-35))) or (50))
		elseif o >= 154 and o <= 170 then
			o, c, l = 21, pairs, i.Character
			l, p = l.GetChildren, l
		elseif o >= 171 and o <= 181 then
			d, k = "Bomb", e.Name
			b = (k == d)
			o = (((g <= _) and (39277 / o)) or (263 - o))
		elseif o >= 182 and o <= 197 then
			b = b(k, d)
			o = ((b and (181)) or (82))
		elseif o >= 198 and o <= 217 then
			l, j = "Bomb", i.Character
			o, j, c = (o + (-194)), j.FindFirstChild, j
		elseif o == 218 then
			c, l, p = c(unpack(l))
			c, l, p = iter(c, l, p)
			a, e = c(l, p)
			p = a
			o = (((p == nil) and (118)) or (50))
		elseif o == 238 then
			_, g, j = 154, 219, i.Character
			o = ((j and (217)) or (118))
		else
			break
		end
	end
	end
end

fn_fa = function(up)
	return function(i)
	local b, c, j, g, d, l, _, a, k, e
	_ = 126
	while true do
		if _ == 7 then
			return j
		elseif _ == 114 then
			_, b, k = 161, up[1].value, e
		elseif _ >= 123 and _ <= 125 then
			_ = (342 - _)
			b(k, d)
		elseif _ == 126 then
			c = {}
			c, _, j, l = pairs, 229, c, i
		elseif _ >= 127 and _ <= 132 then
			k = table
			_, k, b, d = 123, j, k.insert, e
		elseif _ == 161 then
			b = b(k)
			_ = ((b and (132)) or (219))
		elseif _ == 219 then
			a, e = c(l, g)
			g = a
			_ = (((g == nil) and (7)) or (114))
		elseif _ == 229 then
			c, l, g = c(l)
			c, l, g = iter(c, l, g)
			a, e = c(l, g)
			g = a
			_ = (((g == nil) and 7) or 114)
		else
			break
		end
	end
	end
end

fn_Ub = function()
	return function(i)
	local c, b, g, e, j, _, d
	_ = 248
	while true do
		if _ <= 44 then
			g = i.Character
			d = g.Humanoid
			c, d = d.Health, 0
			j = (c > d)
			_ = (((e < d) and (248)) or (108))
		elseif _ >= 45 and _ <= 107 then
			e = 33
			_ = ((j and (44)) or (9504 / _))
		elseif _ == 108 then
			return j
		elseif _ >= 109 and _ <= 156 then
			j, d = i.Character, "Humanoid"
			_, c, j = (34008 / _), j, j.FindFirstChild
		elseif _ >= 157 and _ <= 162 then
			e, b = 21, 219
			_ = ((j and (_ + (-6))) or (_ + (-74)))
		elseif _ >= 163 and _ <= 173 then
			j = i.Character
			_ = (((e > b) and (_ + (-11))) or (_ + (-129)))
		elseif _ >= 174 and _ <= 218 then
			j = j(c, d)
			_ = (((e >= b) and (156)) or (306 - _))
		elseif _ == 248 then
			b, j, e = 65, i, 109
			_ = ((j and (173)) or (162))
		else
			break
		end
	end
	end
end

fn_Ca = function(up)
	return function()
	local g, _, d, b, c, e
	_ = 42
	while true do
		if _ == 42 then
			e = up[1].value
			_ = ((e and (58)) or (50))
		elseif _ >= 43 and _ <= 50 then
			e = 0
			e = {value = e}
			b = nil
			b = {value = b}
			_, b[2] = (291 - _), b
			d = up[9].value
			g, c = fn_oe({h[4], h[8], b, h[3], e, h[5], h[7], h[6], h[2]}), d.RenderStepped
			d, c = c, c.Connect
		elseif _ >= 51 and _ <= 58 then
			_, e = (13630 / _), up[1].value
			b, e = e, e.Disconnect
		elseif _ >= 59 and _ <= 235 then
			_ = (285 - _)
			e(b)
		elseif _ >= 236 then
			c = c(d, g)
			up[1].value = c
			return
		else
			break
		end
	end
	end
end

fn_w = function(up)
	return function(i, j)
	local c, l, e, k, a, g, _, b
	_ = 3
	while true do
		if _ == 3 then
			c, g = (j - i), RaycastParams
			_, l = 108, g.new
		elseif _ == 105 then
			e, a = g.Position, false
			return a, e
		elseif _ == 108 then
			l = l()
			a, b = {}, up[1].value
			e = b.Character
			a[1] = e
			g = a
			l.FilterDescendantsInstances = g
			e = Enum
			a = e.RaycastFilterType
			g = a.Exclude
			l.FilterType = g
			_, b, k, g, e = 202, c, l, workspace, i
			g, a = g.Raycast, g
		elseif _ == 202 then
			g = g(a, e, b, k)
			_ = ((g and (105)) or (213))
		elseif _ >= 203 then
			a, e = true, nil
			return a, e
		else
			break
		end
	end
	end
end

fn_kd = function()
	return function(i, j)
	local g, k, l, e, c, d, a, _
	_ = 225
	while true do
		if _ <= 11 then
			_ = ((c and (140 - _)) or (1969 / _))
		elseif _ >= 12 and _ <= 25 then
			c = c(l, g)
			g, a = j.Size, 2
			l, _, e = (g / a), (118 - _), math
			a, e = e.abs, c.X
		elseif _ >= 26 and _ <= 34 then
			_, c = 11, c(l, g)
		elseif _ >= 35 and _ <= 56 then
			a = a(e)
			e = l.Z
			g = (a <= e)
			_ = (((k < d) and (230 - _)) or (84))
		elseif _ == 57 then
			k, d = 155, 105
			_ = ((g and (13509 / _)) or (84))
		elseif _ >= 58 and _ <= 92 then
			return g
		elseif _ == 93 then
			a = a(e)
			e = l.X
			g = (a <= e)
			_ = ((g and (241)) or (57))
		elseif _ >= 94 and _ <= 129 then
			c, g = j.CFrame, i
			c, _, l = c.pointToObjectSpace, (154 - _), c
		elseif _ >= 130 and _ <= 160 then
			_, c, g, l = (_ + (-126)), j.IsA, "Part", j
		elseif _ >= 161 and _ <= 190 then
			c = true
			return c
		elseif _ == 191 then
			a = a(e)
			e = l.Y
			g = (a <= e)
			_ = (((k >= d) and (57)) or (241))
		elseif _ == 225 then
			c, d, k = j, 55, 178
			_ = ((c and (160)) or (11))
		elseif _ >= 226 and _ <= 237 then
			_, e = 51, math
			e, a = c.Z, e.abs
		elseif _ >= 238 then
			e = math
			a, _, e = e.abs, 191, c.Y
		else
			break
		end
	end
	end
end

fn_Na = function(up)
	return function(K, j, E, t)
	local e, A, a, O, n, l, g, H, y, B, k, F, o, G, r, x, C, D, J, b, p, u, s, f, c, i, v, q, w, L, I, _, M, m, N
	N = 193
	while true do
		if N <= 1 then
			N = (((q ~= q) and (N + 77)) or (N + 25))
		elseif N == 2 then
			N = (((p > 0) and (4)) or (290 / N))
		elseif N == 3 then
			N = (((L <= 0) and (N + 13)) or (155))
		elseif N == 4 then
			N = (((H > _) and (236 / N)) or (580 / N))
		elseif N >= 5 and N <= 8 then
			_ = math
			H, N, _ = _.rad, (N + 104), L
		elseif N == 9 then
			N, J = (1377 / N), J(k, w, D)
			e, k, J = J, K, up[2].value
			w = e
		elseif N >= 10 and N <= 14 then
			o = 253
			N = ((i and (N + 105)) or (253))
		elseif N == 15 then
			N = (((J ~= J) and (113)) or (222 - N))
		elseif N >= 16 and N <= 23 then
			N = (((M < O) and (42)) or (N + 139))
		elseif N >= 24 and N <= 25 then
			N = (((L ~= L) and (126)) or (250))
		elseif N == 26 then
			N = (((q <= 0) and (78)) or (N + (-18)))
		elseif N == 27 then
			N = (((L < I) and (N + 42)) or (178))
		elseif N >= 28 and N <= 30 then
			return I
		elseif N == 31 then
			N, _, p, e = (5177 / N), up[3].value, I, t
		elseif N == 32 then
			i, B = c.Character, "HumanoidRootPart"
			N, i, F = (3200 / N), i.FindFirstChild, i
		elseif N == 33 then
			N = ((b and (36)) or (34))
		elseif N == 34 then
			N = (((a > M) and (N + 205)) or (75))
		elseif N >= 35 and N <= 36 then
			b = 10
			N, a = 34, (a + b)
		elseif N == 37 then
			N = ((b and (236)) or (138))
		elseif N >= 38 and N <= 40 then
			N = ((H and (147 - N)) or (192))
		elseif N >= 41 and N <= 42 then
			M, L, G, A = 0, {}, 71, K
			L, q, O, I = M, 30, L, 315
			N = (((I ~= I) and (2898 / N)) or (122 - N))
		elseif N >= 43 and N <= 46 then
			p = p(e, J)
			N = ((p and (151)) or (N + 146))
		elseif N >= 47 and N <= 49 then
			N, w = 154, pack(w(D))
		elseif N >= 50 and N <= 51 then
			L = (L + q)
			N = (((q > 0) and (255)) or (211))
		elseif N == 52 then
			N = (((L > I) and (69)) or (N + (-51)))
		elseif N == 53 then
			H = (H + p)
			N = (((p > 0) and (12031 / N)) or (5353 / N))
		elseif N == 54 then
			v = 8
			b = (k > v)
			N = ((b and (186 - N)) or (87 - N))
		elseif N >= 55 and N <= 58 then
			f = (m - K)
			a, f = f.Magnitude, 3
			N = (((a > f) and (13108 / N)) or (N + 55))
		elseif N == 59 then
			return K
		elseif N == 60 then
			p = p(e, J, k)
			N, _, p = (N + (-14)), p, up[3].value
			e, J = _, t
		elseif N >= 61 and N <= 64 then
			N = (((J <= 0) and (98)) or (15))
		elseif N >= 65 and N <= 66 then
			A, M, N, s = r, "HumanoidRootPart", 187, r.FindFirstChild
		elseif N == 67 then
			J = J(k)
			D, k = math, 0
			N, D, w = 49, H, D.sin
		elseif N >= 68 and N <= 69 then
			L, N, G, C, I = pairs, 200, 228, 115, O
		elseif N >= 70 and N <= 71 then
			N, q = 95, (A * M)
			H, I = Vector3, (K + q)
			p, H, q, _ = I.Z, I.X, H.new, K.Y
		elseif N >= 72 and N <= 73 then
			N = ((I and (146)) or (131 - N))
		elseif N == 74 then
			g = 3
			N, B = 253, (F * g)
			a = (a + B)
		elseif N == 75 then
			p = (p + J)
			N = (((J > 0) and (12825 / N)) or (61))
			k = p
		elseif N == 76 then
			N, b = 54, 15
			a = (a + b)
		elseif N >= 77 and N <= 79 then
			N = (((L < I) and (N + (-9))) or (N + (-70)))
		elseif N == 80 then
			N = (((q > 0) and (132 - N)) or (80 / N))
		elseif N >= 81 and N <= 82 then
			q, H = q(H, _)
			_ = q
			N = ((_ and (2542 / N)) or (261 - N))
		elseif N == 83 then
			N = (((p ~= p) and (4897 / N)) or (N + 76))
		elseif N >= 84 and N <= 87 then
			_(p, unpack(e))
			N = (((G < k) and (229)) or (50))
		elseif N == 88 then
			N = (((M > O) and (42)) or (91 - N))
		elseif N >= 89 and N <= 95 then
			q = q(H, _, p)
			I, q, N, H = q, up[2].value, (177 - N), K
			_ = I
		elseif N >= 96 and N <= 98 then
			N = (((p < e) and (113)) or (15))
		elseif N >= 99 and N <= 100 then
			i = i(F, B)
			N = (((G < C) and (11300 / N)) or (113 - N))
		elseif N == 101 then
			N = (((p <= 0) and (17776 / N)) or (184 - N))
		elseif N >= 102 and N <= 107 then
			k = (H - K)
			k, J = 1, k.Magnitude
			N, e = 60, (J - k)
			p = (A * e)
			e, _ = Vector3, (K + p)
			e, k, p, J = _.X, _.Z, e.new, K.Y
		elseif N >= 108 and N <= 109 then
			return A
		elseif N == 110 then
			f = f(b, v, u)
			f, w = 2, f
			k = (a - f)
			N = (((x <= f) and (5940 / N)) or (234))
		elseif N >= 111 and N <= 112 then
			N, H = 67, H(_)
			p = table
			p, J, _ = O, Vector3, p.insert
			k, e = math, J.new
			k, J = H, k.cos
		elseif N == 113 then
			H, _ = L(I, q)
			q = H
			N = (((q == nil) and (150)) or (181))
		elseif N == 114 then
			return e
		elseif N >= 115 and N <= 116 then
			N = (((p < e) and (N + (-3))) or (323 - N))
		elseif N >= 117 and N <= 125 then
			B = c.Character
			N, F = (14986 / N), B.HumanoidRootPart
			i = F.Position
			B = (w - i)
			F, g = B.Magnitude, math
			B, g, l = g.min, f, F
		elseif N == 126 then
			N = (((M < O) and (42)) or (N + (-55)))
		elseif N == 127 then
			B = B(g, l)
			f = B
			N = (((c == j) and (74)) or (284 - N))
		elseif N == 128 then
			N = (((J > 0) and (194)) or (345 - N))
		elseif N >= 129 and N <= 132 then
			N, v = 33, 20
			b = (k < v)
		elseif N == 133 then
			i = c.Character
			N = ((i and (32)) or (13))
		elseif N >= 134 and N <= 143 then
			N = ((D and (76)) or (54))
		elseif N == 144 then
			v = 12
			b = (f > v)
			N = ((b and (229)) or (37))
		elseif N == 145 then
			N = (((p ~= p) and (307 - N)) or (329 - N))
		elseif N >= 146 and N <= 148 then
			H = (A - K)
			H, q, _, p = 5, H.Unit, 15, 2
			N = (((_ ~= _) and (59)) or (148 - N))
		elseif N == 149 then
			N = (((L > 0) and (323 - N)) or (3576 / N))
		elseif N == 150 then
			N, I, L, q, G, x = 177, K, up[2].value, A, 157, 51
		elseif N == 151 then
			return _
		elseif N >= 152 and N <= 153 then
			J, k = J(k, w)
			w = J
			N = ((w and (N + 98)) or (168))
		elseif N == 154 then
			N, e = 84, pack(e(J, k, unpack(w)))
		elseif N == 155 then
			N = (((L ~= L) and (6510 / N)) or (71))
		elseif N >= 156 and N <= 158 then
			g = 1.5
			B = (F * g)
			a = (a + B)
			N = (((o <= g) and (10833 / N)) or (253))
		elseif N == 159 then
			N, J = (168 - N), (q * H)
			k, e = Vector3, (K + J)
			w, J, D, k = K.Y, k.new, e.Z, e.X
		elseif N >= 160 and N <= 162 then
			N = (((H < _) and (N + (-103))) or (25758 / N))
		elseif N >= 163 and N <= 167 then
			N, _ = 179, _(p, e)
		elseif N >= 168 and N <= 170 then
			N = ((w and (114)) or (221 - N))
		elseif N == 171 then
			N = (((p > e) and (113)) or (61))
		elseif N >= 172 and N <= 174 then
			N = (((M > O) and (42)) or (4176 / N))
		elseif N == 175 then
			b, v, u = b(v)
			b, v, u = iter(b, v, u)
			n, c = b(v, u)
			u = n
			N = (((u == nil) and (N + (-31))) or (133))
		elseif N == 176 then
			N = (((H < _) and (10384 / N)) or (83))
		elseif N == 177 then
			L, I = L(I, q)
			q = (not L)
			N = ((q and (72)) or (109))
		elseif N == 178 then
			N = (((q ~= q) and (12282 / N)) or (186 - N))
		elseif N == 179 then
			N = ((_ and (29)) or (7160 / N))
		elseif N >= 180 and N <= 181 then
			e, p, J = 25, 6, 3
			k = p
			N = (((e ~= e) and (20453 / N)) or (128))
		elseif N >= 182 and N <= 186 then
			N = (((p <= 0) and (N + (-22))) or (29256 / N))
		elseif N == 187 then
			s = s(A, M)
			y = (not s)
			N = (((G < x) and (195 - N)) or (37026 / N))
		elseif N >= 188 and N <= 191 then
			return K
		elseif N == 192 then
			M = (M + L)
			N = (((L > 0) and (16896 / N)) or (3))
		elseif N == 193 then
			x, G, y = 37, 187, up[1].value
			r = y.Character
			y = (not r)
			N = ((y and (198)) or (65))
		elseif N == 194 then
			N = (((p > e) and (N + (-81))) or (N + 23))
		elseif N >= 195 and N <= 197 then
			M = (K - y)
			L, O, M, A = (-2), 5, 15, M.Unit
			N = (((O ~= O) and (42)) or (149))
		elseif N == 198 then
			x = 179
			N = ((y and (37224 / N)) or (249))
		elseif N >= 199 and N <= 200 then
			L, I, q = L(I)
			L, I, q = iter(L, I, q)
			H, _ = L(I, q)
			q = H
			N = (((q == nil) and (30000 / N)) or (36200 / N))
		elseif N >= 201 and N <= 204 then
			a, b = 0, math
			N, b, f, v = (N + (-29)), pairs, b.huge, E
		elseif N >= 205 and N <= 207 then
			N, D = 223, (_ * k)
			m, w = Vector3, (K + D)
			m, f, a, D = w.X, w.Z, K.Y, m.new
		elseif N >= 208 and N <= 211 then
			N = (((q <= 0) and (5697 / N)) or (178))
		elseif N >= 212 and N <= 213 then
			N = (((J <= 0) and (329 - N)) or (420 - N))
		elseif N >= 214 and N <= 217 then
			N = (((J ~= J) and (116)) or (213))
		elseif N >= 218 and N <= 222 then
			w = w(D, m)
			N = (((G < x) and (N + (-15))) or (168))
		elseif N == 223 then
			N, D = 246, D(m, a, f)
			m, w, D = K, D, up[2].value
			a = w
		elseif N == 224 then
			f = f(b, v)
			a = (not f)
			N = ((a and (113)) or (428 - N))
		elseif N >= 225 and N <= 226 then
			v = 2
			b = (a - v)
			f = (_ * b)
			b, w = Vector3, (K + f)
			v, b, N, f, u = K.Y, w.X, 110, b.new, w.Z
		elseif N == 227 then
			N = (((H > _) and (N + (-168))) or (328 - N))
		elseif N >= 228 and N <= 233 then
			N, v = 37, 30
			b = (f < v)
		elseif N == 234 then
			f, b, N, v = up[3].value, w, (52416 / N), t
		elseif N >= 235 and N <= 238 then
			b = 25
			N, a = (N + (-98)), (a + b)
		elseif N >= 239 and N <= 245 then
			N, A, M = 75, w, a
		elseif N == 246 then
			D, m = D(m, a)
			a = (not D)
			N = ((a and (254)) or (234))
		elseif N >= 247 and N <= 249 then
			A = j.Character
			s = A.HumanoidRootPart
			y = s.Position
			A = (K - y)
			A, s = 8, A.Magnitude
			N = (((s < A) and (197)) or (42))
		elseif N == 250 then
			N = (((L <= 0) and (376 - N)) or (17750 / N))
		elseif N == 251 then
			N, D, w, m = 222, e, up[3].value, t
		elseif N >= 252 and N <= 253 then
			n, c = b(v, u)
			u = n
			N = (((u == nil) and (36432 / N)) or (33649 / N))
		elseif N == 254 then
			N = ((m and (58)) or (113))
		elseif N >= 255 then
			N = (((L > I) and (69)) or (53805 / N))
		else
			break
		end
	end
	end
end

fn_tc = function(up)
	return function(i, j, c)
	local r, e, x, n, u, l, g, k, s, m, q, d, o, y, b, t, _, v, p
	o = 85
	while true do
		if o <= 1 then
			y = t.value.CFrame
			o, y, up[4].value = (139 / o), true, y
			up[2].value = y
		elseif o >= 2 and o <= 9 then
			y = false
			return y
		elseif o >= 10 and o <= 75 then
			t = (not i)
			o = (((n < m) and (1)) or (86))
		elseif o == 76 then
			o = ((t and (126)) or (o + 147))
		elseif o == 85 then
			n, m = 52, 22
			j = {value = j}
			c = {value = c}
			t = up[1].value
			o = ((t and (86)) or (74))
		elseif o == 86 then
			o = ((t and (o + (-10))) or (15394 / o))
		elseif o >= 87 and o <= 106 then
			t = false
			return t
		elseif o >= 107 and o <= 126 then
			m, n = 45, 35
			o = ((t and (243)) or (173))
		elseif o >= 127 and o <= 132 then
			r = r(y, s)
			r = {value = r}
			y = (not t.value)
			o = ((y and (29964 / o)) or (152))
		elseif o >= 133 and o <= 146 then
			y = r.value.CFrame
			y = {value = y}
			b = {}
			s = b
			s = {value = s}
			g, u, x = 0.5, {}, {}
			x.limit = g
			g = 0
			x.offset = g
			q, g, d = 1, {}, x
			g.limit = q
			q = (-7)
			g.offset = q
			v, x, q = 1.5, g, {}
			q.limit = v
			v = (-14)
			q.offset = v
			g, v, _ = q, {}, 2
			v.limit = _
			_ = (-21)
			v.offset = _
			p, _, q = 3, {}, v
			_.limit = p
			p = (-27)
			_.offset = p
			p, e, v = {}, 4, _
			p.limit = e
			e = (-36)
			p.offset = e
			_, k, e = p, math, {}
			l = k.huge
			e.limit = l
			l = (-43)
			e.offset = l
			p = e
			u[1], u[2], u[3], u[4], u[5], u[6], u[7] = d, x, g, q, v, _, p
			b = u
			b = {value = b}
			o, d = 182, task
			u, d = d.spawn, fn_Ve({h[3], h[1], y, r, s, c, b, h[4], j, h[2], t})
		elseif o == 147 then
			y, t, o, r = "HumanoidRootPart", j.value.FindFirstChild, 185, j.value
		elseif o >= 148 and o <= 172 then
			o, y = 227, (not r.value)
		elseif o == 173 then
			r = c.value.Character
			t = (not r)
			o = (((n <= m) and (42039 / o)) or (74))
		elseif o >= 174 and o <= 179 then
			o, t = (13604 / o), (not j.value)
		elseif o >= 180 and o <= 184 then
			u = u(d)
			up[1].value, u = u, true
			return u
		elseif o == 185 then
			o, t = 132, t(r, y)
			t = {value = t}
			s, r = "HumanoidRootPart", c.value.Character
			r, y = r.FindFirstChild, r
		elseif o >= 186 and o <= 222 then
			s = up[2].value
			y = (not s)
			o = ((y and (210 - o)) or (o + (-70)))
		elseif o >= 223 and o <= 226 then
			o, t = (349 - o), (not c.value)
		elseif o == 227 then
			o = ((y and (2043 / o)) or (209))
		elseif o >= 228 then
			o = ((t and (349 - o)) or (147))
		else
			break
		end
	end
	end
end

fn_Fb = function(up)
	return function()
	local a, _, d, b, g, i, c
	_ = 148
	while true do
		if _ <= 93 then
			d, _, g, a = c.FindFirstChild, (209 - _), c, "Bomb"
		elseif _ == 94 then
			c = c(d, g)
			_ = ((c and (24)) or (192))
		elseif _ >= 95 and _ <= 100 then
			d, _, c, b = "Bomb", 254, i, i.FindFirstChild
		elseif _ >= 101 and _ <= 102 then
			g, c = "Backpack", up[1].value
			d, _, c = c, (9588 / _), c.FindFirstChild
		elseif _ == 148 then
			b = up[1].value
			i = b.Character
			b = (not i)
			_ = ((b and (184)) or (100))
		elseif _ >= 166 and _ <= 183 then
			return d
		elseif _ == 184 then
			b = nil
			return b
		elseif _ >= 185 and _ <= 191 then
			d = d(g, a)
			_ = ((d and (351 - _)) or (192))
		elseif _ == 192 then
			d = nil
			return d
		elseif _ >= 193 and _ <= 195 then
			return b
		elseif _ >= 196 then
			b = b(c, d)
			_ = ((b and (_ + (-59))) or (102))
		else
			break
		end
	end
	end
end

fn_ub = function(up)
	return function()
	local j, c, n, l, m, e, b, _, d, a, k, i
	_ = 193
	while true do
		if _ <= 29 then
			n, a = j(c, l)
			l = n
			_ = (((l == nil) and (66)) or (127))
		elseif _ >= 30 and _ <= 33 then
			_, e = 185, e(b)
			k, b, e = "time", e, e.find
		elseif _ >= 34 and _ <= 35 then
			j, c, l = j(unpack(c))
			j, c, l = iter(j, c, l)
			n, a = j(c, l)
			l = n
			_ = (((l == nil) and (66)) or (_ + 93))
		elseif _ == 36 then
			_ = ((e and (215)) or (1044 / _))
		elseif _ == 56 then
			e = e(b, k)
			_ = ((e and (180)) or (141))
		elseif _ >= 57 and _ <= 65 then
			_ = ((e and (105)) or (203))
		elseif _ == 66 then
			j = nil
			return j
		elseif _ >= 67 and _ <= 72 then
			_, b = 33, string
			b, e = a.Name, b.lower
		elseif _ >= 73 and _ <= 85 then
			e = e(b, k)
			_ = (((d <= m) and (102)) or (15300 / _))
		elseif _ >= 86 and _ <= 102 then
			return e
		elseif _ >= 103 and _ <= 125 then
			e = a.Value
			return e
		elseif _ == 126 then
			e = e(b)
			_ = ((e and (102)) or (29))
		elseif _ >= 127 and _ <= 129 then
			e, b, _, k = a.IsA, a, 244, "TextLabel"
		elseif _ == 130 then
			_, b = 214, string
			b, e = a.Name, b.lower
		elseif _ >= 131 and _ <= 142 then
			k, _, e, b = "IntValue", 85, a.IsA, a
		elseif _ >= 143 and _ <= 170 then
			_, c, l, j = (355 - _), i.GetDescendants, i, ipairs
		elseif _ == 171 then
			b, d, e, m, _, k = a, 112, a.IsA, 28, 56, "NumberValue"
		elseif _ == 175 then
			j = nil
			return j
		elseif _ >= 176 and _ <= 180 then
			_ = ((e and (72)) or (62))
		elseif _ >= 181 and _ <= 185 then
			_, e = (11470 / _), e(b, k)
		elseif _ >= 186 and _ <= 191 then
			_, e = (_ + (-155)), e(b, k)
		elseif _ == 193 then
			_, i = 194, up[1].value
		elseif _ == 194 then
			i = i()
			j = (not i)
			_ = ((j and 175) or 243)
		elseif _ >= 195 and _ <= 203 then
			n, a = j(c, l)
			l = n
			_ = (((l == nil) and (143)) or (171))
		elseif _ >= 204 and _ <= 213 then
			_, c = 34, pack(c(l))
		elseif _ == 214 then
			e = e(b)
			_, e, b, k = (_ + (-23)), e.find, e, "time"
		elseif _ >= 215 and _ <= 229 then
			e, _, b = tonumber, 126, a.Text
		elseif _ == 230 then
			_, c = 240, pack(c(l))
		elseif _ == 240 then
			j, c, l = j(unpack(c))
			j, c, l = iter(j, c, l)
			n, a = j(c, l)
			l = n
			_ = (((l == nil) and (143)) or 171)
		elseif _ == 243 then
			l, _, c, j = i, 230, i.GetDescendants, ipairs
		elseif _ >= 244 then
			e = e(b, k)
			_ = ((e and (130)) or (36))
		else
			break
		end
	end
	end
end

fn_Wd = function(up)
	return function()
	local b, _, e
	_ = 29
	while true do
		if _ == 18 then
			e(b)
			return
		elseif _ == 29 then
			_, e, b = 18, spawn, fn_Kf({a[1], a[9], a[4], a[11], a[3], a[5], a[7], a[6], a[13], a[10], a[14], a[12], a[2], a[8]})
		else
			break
		end
	end
	end
end

fn_Cc = function(up)
	return function()
	local b, _, e
	_ = 94
	while true do
		if _ == 94 then
			b, _, e = fn_Xe({a[1], a[2], a[4], a[6], a[3], a[5]}), 185, spawn
		elseif _ == 185 then
			e(b)
			return
		else
			break
		end
	end
	end
end

fn_da = function(up)
	return function()
	local _, b, e
	_ = 1
	while true do
		if _ == 1 then
			e, _, b = spawn, 23, fn_ge({a[1], a[2], a[4], a[6], a[3], a[5], a[7]})
		elseif _ == 23 then
			e(b)
			return
		else
			break
		end
	end
	end
end

fn_hd = function(up)
	return function(e)
	local d, g, _, b
	_ = 101
	while true do
		if _ <= 92 then
			return
		elseif _ == 93 then
			b()
			_ = (((d > g) and (124)) or (5))
		elseif _ == 101 then
			g, d, b = 135, 108, "Player Evasion"
			_ = (((e == b) and (191)) or (124))
		elseif _ == 118 then
			b()
			_ = (((d > g) and (_ + 13)) or (590 / _))
		elseif _ >= 119 and _ <= 130 then
			d, b, g = 56, "Go to Up + Spin", 79
			_ = (((e == b) and (255 - _)) or (620 / _))
		elseif _ == 131 then
			_, b = 93, up[2].value
		elseif _ >= 132 then
			_, b = 118, up[1].value
		else
			break
		end
	end
	end
end

fn_ob = function(up)
	return function(i)
	local l, u, q, d, b, o, w, a, v, k, c, g, s, e, j, m, r, p, t, _
	o = 245
	while true do
		if o == 2 then
			c, t, r = c(unpack(t))
			c, t, r = iter(c, t, r)
			a, s = c(t, r)
			r = a
			o = (((r == nil) and (109)) or (126))
		elseif o >= 3 and o <= 21 then
			u, d, m = u(d)
			u, d, m = iter(u, d, m)
			g, q = u(d, m)
			m = g
			o = (((m == nil) and (150)) or (131))
		elseif o >= 22 and o <= 28 then
			b = b(u)
			o, d, u = (49 - o), b, pairs
		elseif o >= 29 and o <= 65 then
			g, q = u(d, m)
			m = g
			o = (((m == nil) and (150)) or (131))
		elseif o >= 66 and o <= 73 then
			o, u = (o + 102), table
			u, d, b = j, s, u.insert
		elseif o >= 74 and o <= 83 then
			u, o, b = s, (o + (-55)), up[1].value
		elseif o >= 84 and o <= 125 then
			return j
		elseif o == 126 then
			u, b = "Lava", s.Name
			o = (((b == u) and (9198 / o)) or (378 - o))
		elseif o >= 127 and o <= 131 then
			o, _ = (29082 / o), table
			_, p, v = j, q, _.insert
		elseif o >= 132 and o <= 174 then
			a, s = c(t, r)
			r = a
			o = (((r == nil) and (109)) or (o + (-24)))
		elseif o == 175 then
			b(u, d)
			o = (((e < l) and (131)) or (44100 / o))
		elseif o == 178 then
			o, t = 2, pack(t(r))
		elseif o >= 194 and o <= 221 then
			u = u(d)
			b, u = (#u), 0
			o = (((b > u) and (277 - o)) or (o + (-44)))
		elseif o == 222 then
			v(_, p)
			o = (((k <= w) and (18426 / o)) or (65))
		elseif o == 245 then
			c, o, w, k, e, l = {}, 178, 5, 201, 142, 127
			t, c, j, r = i.GetChildren, pairs, c, i
		elseif o >= 246 then
			u, o, d = s.GetChildren, 194, s
		else
			break
		end
	end
	end
end

fn_ec = function(up)
	return function(i)
	local m, _, n, l, c, k, e, b, a, d, j
	_ = 89
	while true do
		if _ == 15 then
			l = l(n, a, e)
			_, j.Position = 231, l
			l = workspace
			j.Parent = l
			l = true
			j.CanCollide = l
			a, n, l = i, i.GetDebugId, tostring
		elseif _ == 53 then
			k = k(unpack(d))
			_, e = 15, (b .. k)
			n = (a .. e)
			c = (l .. n)
			j.Name = c
			n, c = Vector3, i.Position
			n, l, b, e = c.X, n.new, 1, c.Y
			e, a = c.Z, (e + b)
		elseif _ == 65 then
			j = j(c)
			_, c = 179, 1
			j.Transparency = c
			m, b, l, a, d, k = i, "_", "LavaCopy_", i.Name, i.GetDebugId, tostring
		elseif _ == 79 then
			l = l(unpack(n))
			n, e = up[1].value, {}
			e.original = i
			e.copy = j
			a = e
			n[l] = a
			e, n = {}, up[2].value
			e.pos = c
			b = i.Size
			e.size = b
			a = e
			n[l] = a
			return j
		elseif _ == 89 then
			j, _, c = i.Clone, 65, i
		elseif _ == 179 then
			_, d = 53, pack(d(m))
		elseif _ == 231 then
			_, n = 79, pack(n(a))
		else
			break
		end
	end
	end
end

fn_ed = function(up)
	return function()
	local n, o, b, a, d, g, e, j, k, m, c, i, l
	o = 237
	while true do
		if o <= 11 then
			e = n.copy
			a = e.Parent
			o = (((k >= d) and (o + 49)) or (56 - o))
		elseif o == 20 then
			i, j, c = i(unpack(j))
			i, j, c = iter(i, j, c)
			l, n = i(j, c)
			c = l
			o = (((c == nil) and 129) or (227))
		elseif o == 24 then
			a = n.copy
			o = ((a and (11)) or (1440 / o))
		elseif o == 33 then
			j, o, i = workspace, 174, pairs
			j, c = j.GetChildren, j
		elseif o == 45 then
			l, n = i(j, c)
			c = l
			o = (((c == nil) and (174 - o)) or (227))
		elseif o == 57 then
			i, j, c = i(j)
			i, j, c = iter(i, j, c)
			l, n = i(j, c)
			c = l
			o = (((c == nil) and 33) or (24))
		elseif o >= 60 and o <= 80 then
			o = ((a and (8640 / o)) or (158 - o))
		elseif o == 81 then
			a = a(e, b)
			o = ((a and (13608 / o)) or (45))
		elseif o >= 82 and o <= 98 then
			l, n = i(j, c)
			c = l
			o = (((c == nil) and (3234 / o)) or (24))
		elseif o >= 99 and o <= 108 then
			o = (o + (-63))
			a(e)
		elseif o == 129 then
			j = {}
			i = j
			j, up[1].value = {}, i
			i = j
			up[2].value = i
			return
		elseif o >= 130 and o <= 144 then
			a = n.copy
			a, o, e = a.Destroy, (o + 92), a
		elseif o >= 145 and o <= 173 then
			a, o, e = n.Destroy, (o + (-60)), n
		elseif o == 174 then
			o, j = 20, pack(j(c))
		elseif o >= 175 and o <= 235 then
			b, o, a = "LavaCopy_", (18387 / o), n.Name
			e, a = a, a.find
		elseif o == 236 then
			a(e)
			o = (((m <= g) and (144)) or (98))
		elseif o == 237 then
			j, m, g, o, d, i, k = up[1].value, 247, 110, 57, 134, pairs, 158
		else
			break
		end
	end
	end
end

fn_ua = function(up)
	return function(i, j)
	local d, o, b, k, g, _, c, l, a, p, e
	o = 187
	while true do
		if o <= 113 then
			p = c.copy
			l = p.Parent
			o = (((g >= _) and (o + 43)) or (187))
		elseif o == 114 then
			g = 52
			o = ((l and (118)) or (164))
		elseif o >= 115 and o <= 118 then
			o, p, e, l = (20886 / o), c.copy, Vector3, j.Position
			e, a, k, d = l.X, e.new, l.Y, 3
			k, b = l.Z, (k + d)
		elseif o >= 119 and o <= 135 then
			_, g = 154, 216
			o = ((l and (71)) or (15390 / o))
		elseif o >= 136 and o <= 164 then
			return
		elseif o >= 165 and o <= 177 then
			a = a(e, b, k)
			p.Position = a
			p, a = c.copy, j.Size
			p.Size = a
			e, p = {}, up[2].value
			e.pos = l
			b = j.Size
			e.size = b
			a = e
			p[i] = a
			o = (((g < d) and (187)) or (164))
		elseif o == 187 then
			g, _, l = 220, 105, up[1].value
			c = l[i]
			l = c
			o = ((l and (188)) or (135))
		elseif o >= 188 then
			l = c.copy
			o = (((g <= _) and (187)) or (323 - o))
		else
			break
		end
	end
	end
end

fn_Rc = function(up)
	return function(i, j)
	local a, o, l, e, g, b, c, m, n, k
	o = 232
	while true do
		if o <= 74 then
			a = n
			o = (((m >= g) and (274 - o)) or (180))
		elseif o >= 75 and o <= 184 then
			return a
		elseif o == 185 then
			e, b, g, m = c.pos, j.Position, 186, 21
			a = (e - b)
			a, n = 0.1, a.Magnitude
			b, l, k = c.size, (n > a), j.Size
			e = (b - k)
			e, a = 0.1, e.Magnitude
			n, a = (a > e), l
			o = ((a and (o + (-5))) or (74))
		elseif o >= 186 and o <= 200 then
			l = true
			return l
		elseif o == 232 then
			l = up[1].value
			c = l[i]
			l = (not c)
			o = ((l and (200)) or (185))
		else
			break
		end
	end
	end
end

fn_Ad = function(up)
	return function()
	local _, e, b
	_ = 102
	while true do
		if _ == 1 then
			e(b)
			return
		elseif _ == 102 then
			_, e, b = 1, spawn, fn_vf({a[1], a[2], a[4], a[6], a[3], a[5]})
		else
			break
		end
	end
	end
end

fn_hb = function(up)
	return function(i)
	local l, j, m, d, e, n, c, k, a, b, _
	_ = 110
	while true do
		if _ == 33 then
			_ = ((c and 101) or (50))
		elseif _ == 50 then
			return
		elseif _ == 81 then
			_ = 50
			c(l, n)
		elseif _ == 89 then
			d = d(m)
			b = (k .. d)
			a = (e .. b)
			_, n.Content = 81, a
			a = 1.5
			n.Duration = a
			l, c = c, c.Notify
		elseif _ == 101 then
			up[1].value, _, l = j, 112, _G
			c = l.AutoSettings
			c.ADHESION_FORCE = j
			n, c, a, e = {}, up[2].value, up[3].value, "notification"
		elseif _ == 102 then
			l = 0
			_, c = 33, (j > l)
		elseif _ == 110 then
			j, _, c = tonumber, 119, i
		elseif _ == 112 then
			a = a(e)
			_, n.Title = 224, a
			e, b = up[3].value, "adhesionForce"
		elseif _ == 119 then
			j = j(c)
			c = j
			_ = ((c and (102)) or 33)
		elseif _ == 224 then
			_, e = 89, e(b)
			m, k, d = j, ": ", tostring
		else
			break
		end
	end
	end
end

fn_id = function(up)
	return function(e)
	up[1].value = e
	return
	end
end

fn_Wb = function(up)
	return function()
	local a, _, b, c, k, l, j, g, i
	_ = 131
	while true do
		if _ <= 36 then
			_ = ((l and (_ + 212)) or (159))
		elseif _ == 54 then
			l = "بيخرجك ويدخلك نفس السيرفر..."
			_ = (((b >= k) and (36)) or (248))
		elseif _ >= 55 and _ <= 119 then
			_ = (353 - _)
			i(j)
			j, i = fn_He({h[4], h[3]}), pcall
		elseif _ == 131 then
			i, _, k, b, l, c, g = up[1].value, 189, 228, 252, up[2].value, {}, "reconnecting"
		elseif _ == 138 then
			_ = (_ + (-19))
			i(j, c)
			i, j = wait, 1
		elseif _ >= 139 and _ <= 188 then
			_, l = 248, "Leaving and rejoining same server..."
		elseif _ == 189 then
			l = l(g)
			c.Title = l
			a = _G
			g, a = a.SelectedLanguage, "Arabic"
			l = (g == a)
			_ = ((l and 54) or (36))
		elseif _ == 234 then
			i(j)
			return
		elseif _ >= 235 then
			c.Content = l
			l = 3
			_, c.Duration = 138, l
			j, i = i, i.Notify
		else
			break
		end
	end
	end
end

fn_La = function(up)
	return function()
	local _, e
	_ = 139
	while true do
		if _ <= 57 then
			_, e = 250, up[2].value
		elseif _ >= 58 and _ <= 138 then
			return
		elseif _ == 139 then
			e = up[1].value
			_ = ((e and (57)) or (92))
		elseif _ >= 140 then
			_ = 92
			e()
		else
			break
		end
	end
	end
end

fn_nc = function()
	return function()
	local d, c, b, e, _
	_ = 22
	while true do
		if _ == 22 then
			b, e, _, d = game, loadstring, 52, "https://raw.githubusercontent.com/Cypher666-oss/Ld-/refs/heads/main/PhantomXConfig"
			c, b = b, b.HttpGet
		elseif _ == 52 then
			_, b = 163, pack(b(c, d))
		elseif _ == 126 then
			e = pack(e())
			return unpack(e)
		elseif _ == 163 then
			_, e = 126, e(unpack(b))
		else
			break
		end
	end
	end
end

fn_Ed = function(up)
	return function(i)
	local a, t, g, w, q, c, d, m, b, e, o, r, u, v, s, l, k, p, j, _
	o = 87
	while true do
		if o <= 4 then
			a = a(s)
			r.Title = a
			b = _G
			s, b = b.SelectedLanguage, "Arabic"
			a = (s == b)
			o = ((a and (200)) or (51 - o))
		elseif o >= 5 and o <= 13 then
			o = ((b and (1236 / o)) or (197))
		elseif o == 14 then
			v, _, o, q = g, false, 104, up[2].value
		elseif o >= 15 and o <= 22 then
			m, g = b(u, d)
			d = m
			o = (((d == nil) and (213 - o)) or (224 / o))
		elseif o >= 23 and o <= 29 then
			o = (87 - o)
			b(u, d)
			u, b, d = s.GetDescendants, ipairs, s
		elseif o == 30 then
			o, t = (o + 146), pack(t(r))
		elseif o == 31 then
			c(t)
			c, r, o, s, a = up[6].value, {}, 126, "notification", up[3].value
		elseif o >= 32 and o <= 34 then
			b(u, d)
			o, b, d, u = 77, ipairs, s, s.GetDescendants
		elseif o >= 35 and o <= 36 then
			b = b(u, d)
			o = (((e >= l) and (16)) or (o + 214))
		elseif o == 37 then
			c(t)
			t = {}
			o, c = (148 / o), t
			r, s, c, a, up[5].value = {}, "notification", up[6].value, up[3].value, c
		elseif o >= 38 and o <= 41 then
			b = b(u, d)
			o = ((b and (42)) or (456 / o))
		elseif o == 42 then
			b, d = s.Name, "Wind"
			u, o, b = b, (294 - o), b.find
		elseif o >= 43 and o <= 46 then
			d, o, b = "FakeLag", (o + 85), s.Name
			b, u = b.find, b
		elseif o >= 47 and o <= 49 then
			o = ((a and (o + 37)) or (152))
		elseif o == 50 then
			b, u, d = b(unpack(u))
			b, u, d = iter(b, u, d)
			m, g = b(u, d)
			d = m
			o = (((d == nil) and (o + 31)) or (117 - o))
		elseif o >= 51 and o <= 53 then
			c(t, r)
			o = (((p >= a) and (157 - o)) or (3068 / o))
		elseif o >= 54 and o <= 55 then
			e, p = 40, 37
			o = ((b and (o + 95)) or (113 - o))
		elseif o == 56 then
			d, o, b = "Dance", (92 - o), s.Name
			b, u = b.find, b
		elseif o >= 57 and o <= 58 then
			o, c = 251, game
			j, c = c.CoreGui, pairs
			t, r = j.GetChildren, j
		elseif o == 59 then
			b, o, d = s.Name, 211, "Dance"
			u, b = b, b.find
		elseif o >= 60 and o <= 64 then
			o, u = 208, pack(u(d))
		elseif o >= 65 and o <= 67 then
			o, v, q, _ = (15678 / o), g, up[2].value, true
		elseif o >= 68 and o <= 73 then
			c, t, r = c(unpack(t))
			c, t, r = iter(c, t, r)
			a, s = c(t, r)
			r = a
			o = (((r == nil) and (182 - o)) or (204))
		elseif o == 74 then
			o = (o + 31)
			c(t, r)
		elseif o == 75 then
			k, w = 207, 162
			o = ((b and (8475 / o)) or (o + 6))
		elseif o >= 76 and o <= 77 then
			o, u = 50, pack(u(d))
		elseif o >= 78 and o <= 81 then
			a, s = c(t, r)
			r = a
			o = (((r == nil) and (12879 / o)) or (18711 / o))
		elseif o >= 82 and o <= 83 then
			b, o, d = s.Name, 170, "Phantom"
			u, b = b, b.find
		elseif o >= 84 and o <= 86 then
			r.Content = a
			o, a = (6216 / o), 3
			r.Duration = a
			t, c = c, c.Notify
		elseif o == 87 then
			l, e, up[1].value, p = 161, 80, i, 232
			o = ((i and (242)) or (58))
		elseif o >= 88 and o <= 96 then
			b = b(u, d)
			o = ((b and (o + 158)) or (75))
		elseif o >= 97 and o <= 103 then
			b, o, d, u = up[2].value, (126 - o), false, s
		elseif o == 104 then
			q(v, _)
			o = (((l >= k) and (213 - o)) or (o + (-88)))
		elseif o == 105 then
			return
		elseif o >= 106 and o <= 109 then
			t, o, c = false, (4033 / o), up[4].value
		elseif o >= 110 and o <= 113 then
			d, o, u, b = true, 34, s, up[2].value
		elseif o >= 114 and o <= 123 then
			d, b = "Phantom", s.Name
			o, b, u = (345 - o), b.find, b
		elseif o >= 124 and o <= 128 then
			a = a(s)
			r.Title = a
			b = _G
			b, s = "Arabic", b.SelectedLanguage
			a = (s == b)
			o = ((a and (191)) or (375 - o))
		elseif o == 129 then
			o = ((b and (75)) or (141))
		elseif o >= 130 and o <= 131 then
			b = b(u, d)
			o = (((p < e) and (228)) or (141))
		elseif o >= 132 and o <= 134 then
			b, d = s.Name, "InvisibleGhost"
			o, u, b = (305 - o), b, b.find
		elseif o >= 135 and o <= 141 then
			b, d = s.Name, "InvisibleGhost"
			b, o, u = b.find, 173, b
		elseif o >= 142 and o <= 151 then
			p, e = 128, 217
			o = ((b and (33972 / o)) or (195 - o))
		elseif o == 152 then
			o, a = (12768 / o), "Recording mode disabled"
		elseif o >= 153 and o <= 159 then
			o, t, c = 31, true, up[4].value
		elseif o >= 160 and o <= 170 then
			o, b = 54, b(u, d)
		elseif o == 171 then
			o, b = 12, b(u, d)
		elseif o >= 172 and o <= 173 then
			o, b = 75, b(u, d)
		elseif o >= 174 and o <= 176 then
			c, t, r = c(unpack(t))
			c, t, r = iter(c, t, r)
			a, s = c(t, r)
			r = a
			o = (((r == nil) and (27984 / o)) or (40656 / o))
		elseif o >= 177 and o <= 179 then
			b, o, d = s.Name, 237, "FakeLag"
			u, b = b, b.find
		elseif o >= 180 and o <= 191 then
			o, a = (440 - o), "وضع التصوير مفعل"
		elseif o >= 192 and o <= 199 then
			a, s = c(t, r)
			r = a
			o = (((r == nil) and (o + (-88))) or (204))
		elseif o == 200 then
			o, a = (o + (-153)), "وضع التصوير متوقف"
		elseif o >= 201 and o <= 204 then
			o, d, k, u, b, l = 38, "ScreenGui", 122, s, s.IsA, 55
		elseif o >= 205 and o <= 208 then
			b, u, d = b(unpack(u))
			b, u, d = iter(b, u, d)
			m, g = b(u, d)
			d = m
			o = (((d == nil) and (197)) or (14))
		elseif o >= 209 and o <= 211 then
			b = b(u, d)
			o = (((p > e) and (11394 / o)) or (149))
		elseif o >= 212 and o <= 221 then
			b = b(u, d)
			o = ((b and (o + 30)) or (123))
		elseif o >= 222 and o <= 227 then
			o, b = (54834 / o), b(u, d)
		elseif o == 228 then
			o = ((b and (12)) or (134))
		elseif o >= 229 and o <= 230 then
			m, g = b(u, d)
			d = m
			o = (((d == nil) and (81)) or (o + (-163)))
		elseif o >= 231 and o <= 233 then
			u, o, b, d = s, 96, s.IsA, "ScreenGui"
		elseif o == 234 then
			q(v, _)
			o = (((k >= w) and (o + (-4))) or (228))
		elseif o >= 235 and o <= 239 then
			o, b = (30573 / o), b(u, d)
		elseif o == 240 then
			o, a = (493 - o), "Recording mode enabled"
		elseif o >= 241 and o <= 242 then
			o, c = (272 - o), game
			c, j = pairs, c.CoreGui
			t, r = j.GetChildren, j
		elseif o >= 243 and o <= 247 then
			o = ((b and (o + 3)) or (13832 / o))
		elseif o >= 248 and o <= 249 then
			o = ((a and (62997 / o)) or (489 - o))
		elseif o == 250 then
			o = ((b and (32250 / o)) or (179))
		elseif o == 251 then
			o, t = 73, pack(t(r))
		elseif o == 252 then
			b = b(u, d)
			o = ((b and (o + (-198))) or (20664 / o))
		elseif o == 253 then
			o, r.Content = 52, a
			a = 3
			r.Duration = a
			c, t = c.Notify, c
		elseif o >= 254 then
			b, d = s.Name, "Wind"
			o, b, u = 217, b.find, b
		else
			break
		end
	end
	end
end

fn_W = function(up)
	return function()
	local e, b
	e = nil
	up[1].value, e = e, nil
	up[2].value, e = e, 0
	up[4].value, e = e, false
	b, up[5].value, up[3].value, up[8].value = {}, e, e, e
	e = b
	e, up[7].value = nil, e
	up[6].value = e
	return
	end
end

fn_Hd = function(up)
	return function()
	local g, c, a, d, _, j, e, i, b
	_ = 86
	while true do
		if _ == 3 then
			_ = 50
			i(j, c)
			j, i = fn_yf({h[7], h[6], h[2]}), pcall
		elseif _ == 13 then
			j, _, i = 3, 40, wait
		elseif _ == 40 then
			_ = 107
			i(j)
			i, c, d = up[1].value, up[2].value, "wins"
		elseif _ == 42 then
			_, g = 3, g(a)
			d = (#g)
			c, j, i = (c .. d), i, i.SetTitle
		elseif _ == 50 then
			i(j)
			_ = (((e <= b) and (86)) or 13)
		elseif _ == 65 then
			d = d(g)
			_, i, j, c = 188, i.SetTitle, i, (c .. d)
		elseif _ == 86 then
			e, _, b = 162, 13, 18
		elseif _ == 107 then
			c = c(d)
			_, d, g = 160, up[4].value, "Wins"
		elseif _ == 113 then
			c = c(d)
			g = up[5].value
			_, a, g = 42, g, g.GetPlayers
		elseif _ == 152 then
			c = c(d)
			_, g, d = 65, "Kills", up[4].value
		elseif _ == 160 then
			d = d(g)
			j, _, i, c = i, 240, i.SetTitle, (c .. d)
		elseif _ == 188 then
			_ = 113
			i(j, c)
			i, d, c = up[3].value, "players", up[2].value
		elseif _ == 240 then
			_ = 152
			i(j, c)
			d, c, i = "kills", up[2].value, up[8].value
		else
			break
		end
	end
	end
end

fn_G = function(up)
	return function(e)
	local b, c, g, d, _
	_ = 144
	while true do
		if _ <= 13 then
			b = up[5].value
			_ = ((b and (14)) or (196))
		elseif _ == 14 then
			b = up[5].value
			_, b, c = (75 - _), b.Stop, b
		elseif _ >= 15 and _ <= 40 then
			_, b = (3627 / _), up[4].value
			b, c = b.Destroy, b
		elseif _ >= 41 and _ <= 60 then
			_, b = (_ + 180), up[2].value
		elseif _ == 61 then
			b(c)
			b = nil
			b, up[5].value = false, b
			up[3].value = b
			_ = (((d >= g) and (196)) or (41))
		elseif _ >= 62 and _ <= 74 then
			b = up[4].value
			_ = ((b and (_ + (-35))) or (1))
		elseif _ >= 75 and _ <= 93 then
			b(c)
			b = nil
			_, up[4].value = (93 / _), b
		elseif _ == 144 then
			g, d, up[1].value = 74, 222, e
			_ = ((e and (41)) or (74))
		elseif _ == 196 then
			return
		elseif _ >= 197 then
			_ = 196
			b()
		else
			break
		end
	end
	end
end

fn_v = function(up)
	return function(i)
	local m, k, d, o, j, g, l, _, b, p, a, c, e
	o = 233
	while true do
		if o == 39 then
			c(l, p)
			return
		elseif o == 41 then
			j = 0
			o = (((_ >= j) and 62) or 41)
		elseif o == 54 then
			d = d(m, g)
			b = (k .. d)
			a = (e .. b)
			p.Content = a
			o, a = 39, 1.5
			p.Duration = a
			l, c = c, c.Notify
		elseif o == 60 then
			e = e(b)
			m, k = string, ": "
			m, o, g, d = "%.1f", 54, up[1].value, m.format
		elseif o == 62 then
			o, l = 216, math
			c, l, a, p = l.clamp, j, 1, 0
		elseif o == 76 then
			o, a = 60, a(e)
			p.Title = a
			e, b = up[3].value, "reactionDelay"
		elseif o == 96 then
			j = j(c)
			o = ((j and 62) or 41)
		elseif o == 216 then
			o, c = 76, c(l, p, a)
			p, up[1].value, e, c, a = {}, c, "notification", up[2].value, up[3].value
		elseif o == 233 then
			j, o, c, _ = tonumber, 96, i, 250
		else
			break
		end
	end
	end
end

fn_y = function(up)
	return function(e)
	up[1].value = e
	return
	end
end

fn_lc = function(up)
	return function(i)
	local g, d, a, j, k, l, e, _, c
	_ = 41
	while true do
		if _ <= 29 then
			j = up[3].value
			_, c, j = 100, j, j.Disconnect
		elseif _ == 41 then
			up[1].value = i
			_ = ((i and (147)) or (202))
		elseif _ >= 42 and _ <= 45 then
			return
		elseif _ >= 46 and _ <= 97 then
			e, l, j = _G, {}, up[4].value
			e, a = "Arabic", e.SelectedLanguage
			g = (a == e)
			_ = ((g and (_ + 89)) or (22213 / _))
		elseif _ >= 98 and _ <= 100 then
			j(c)
			j = nil
			up[3].value = j
			_ = (((k > d) and (97)) or (229))
		elseif _ >= 101 and _ <= 119 then
			_ = (_ + (-74))
			j(c, l)
		elseif _ >= 120 and _ <= 160 then
			_, j = (30870 / _), up[2].value
		elseif _ == 161 then
			_ = 45
			j(c, l)
		elseif _ >= 162 and _ <= 180 then
			_, g = (350 - _), "تم تفعيل الوول هوب"
		elseif _ == 181 then
			_, g = (398 - _), "Wall Hop disabled"
		elseif _ >= 182 and _ <= 185 then
			_ = ((g and (204)) or (193))
		elseif _ >= 186 and _ <= 192 then
			_, g = 229, "تم إيقاف الوول هوب"
		elseif _ == 193 then
			_, g = 204, "Wall Hop enabled"
		elseif _ >= 194 and _ <= 202 then
			d, j, k = 60, up[3].value, 69
			_ = ((j and (29)) or (19594 / _))
		elseif _ >= 203 and _ <= 204 then
			l.Title = g
			_, g = (_ + (-85)), ""
			l.Content = g
			g = 3
			l.Duration = g
			j, c = j.Notify, j
		elseif _ >= 205 and _ <= 210 then
			j()
			e, j, l = _G, up[4].value, {}
			e, a = "Arabic", e.SelectedLanguage
			g = (a == e)
			_ = ((g and (_ + (-44))) or (394 - _))
		elseif _ >= 211 and _ <= 217 then
			l.Title = g
			g = ""
			l.Content = g
			g = 3
			l.Duration = g
			_, j, c = 161, j.Notify, j
		elseif _ >= 218 then
			_ = ((g and (446 - _)) or (41449 / _))
		else
			break
		end
	end
	end
end

fn_Md = function(up)
	return function(i)
	local k, _, c, l, e, b, a, j, g
	_ = 96
	while true do
		if _ <= 47 then
			k, j, _, c = 38, pairs, (_ + 79), up[12].value
		elseif _ == 48 then
			j = up[8].value
			_, c, j = (286 - _), j, j.Disconnect
		elseif _ >= 49 and _ <= 51 then
			_, g = (_ + 9), "تم إيقاف الريتش"
		elseif _ >= 52 and _ <= 56 then
			k, j, g, l = 229, up[9].value, up[11].value, up[4].value
			c = l[g]
			_ = ((c and (157)) or (144))
		elseif _ >= 57 and _ <= 59 then
			_ = ((a and (66)) or (171 - _))
		elseif _ >= 60 and _ <= 65 then
			_ = ((g and (234)) or (135))
		elseif _ == 66 then
			_, b, e = 141, a, a.Disconnect
		elseif _ >= 67 and _ <= 77 then
			j = up[8].value
			_ = ((j and (3216 / _)) or (2))
		elseif _ == 78 then
			j(c)
			j, l, e = up[13].value, {}, _G
			a, e = e.SelectedLanguage, "Arabic"
			g = (a == e)
			_ = ((g and (51)) or (_ + (-18)))
		elseif _ >= 79 and _ <= 81 then
			j, c, l = j(c)
			j, c, l = iter(j, c, l)
			g, a = j(c, l)
			l = g
			_ = (((l == nil) and (_ + 167)) or (59))
		elseif _ >= 82 and _ <= 95 then
			_ = 101
			j(c)
		elseif _ == 96 then
			up[1].value = i
			_ = ((i and (56)) or (67))
		elseif _ >= 97 and _ <= 111 then
			return
		elseif _ == 112 then
			g, a = j(c, l)
			l = g
			_ = (((l == nil) and (27776 / _)) or (_ + (-53)))
		elseif _ >= 113 and _ <= 135 then
			_, g = 234, "Reach disabled"
		elseif _ >= 136 and _ <= 143 then
			_ = 112
			e(b)
		elseif _ == 144 then
			c = 1
			_ = (((k <= c) and (_ + 0)) or (157))
		elseif _ >= 145 and _ <= 157 then
			j.HBS = c
			_, j, c = 92, up[3].value, fn_Af({h[5], h[11], h[7], h[6], h[13], h[10]})
		elseif _ >= 158 and _ <= 233 then
			j(c, l)
			_ = (((k < g) and (56)) or (18786 / _))
		elseif _ == 234 then
			l.Title = g
			g = ""
			l.Content = g
			g = 3
			_, l.Duration = 186, g
			j, c = j.Notify, j
		elseif _ >= 235 and _ <= 238 then
			j(c)
			j = nil
			_, up[8].value = (240 - _), j
		elseif _ >= 239 then
			c = {}
			j = c
			_, c, up[12].value, j = 78, fn_Bf({h[2]}), j, up[3].value
		else
			break
		end
	end
	end
end

fn_Kb = function(up)
	return function(i, j)
	local c, l, b, _, k, e, g, a
	_ = 128
	while true do
		if _ <= 1 then
			return
		elseif _ >= 2 and _ <= 29 then
			l = l(g)
			l.AnimationId = c
			_, a, e, g = 196, i, l, i.LoadAnimation
		elseif _ >= 30 and _ <= 56 then
			c = up[1].value
			_ = (((c == j) and (1)) or (57))
		elseif _ == 57 then
			k, b, c = 172, 99, up[2].value
			_ = ((c and (_ + 97)) or (_ + 38))
		elseif _ >= 58 and _ <= 127 then
			k, l, b = 61, up[3].value, 24
			c = l[j]
			_ = ((c and (_ + 65)) or (151))
		elseif _ == 128 then
			b, k, c = 220, 76, (not i)
			_ = ((c and (158)) or (184))
		elseif _ >= 129 and _ <= 153 then
			return
		elseif _ >= 154 and _ <= 157 then
			c = up[2].value
			_, c, l = (_ + 85), c.Stop, c
		elseif _ == 158 then
			_ = ((c and (332 - _)) or (205 - _))
		elseif _ >= 159 and _ <= 160 then
			_, g = 29, Instance
			g, l = "Animation", g.new
		elseif _ >= 161 and _ <= 183 then
			return
		elseif _ >= 184 and _ <= 195 then
			c = (not j)
			_ = (((b <= k) and (_ + (-24))) or (29072 / _))
		elseif _ == 196 then
			g = g(a, e)
			_, up[2].value = 226, g
			g = up[2].value
			g, a = g.Play, g
		elseif _ >= 197 and _ <= 226 then
			g(a)
			up[1].value = j
			_ = (((b < k) and (_ + (-75))) or (95))
		elseif _ >= 227 then
			c(l)
			c = nil
			up[2].value = c
			_ = (((b > k) and (36806 / _)) or (95))
		else
			break
		end
	end
	end
end

fn_Xa = function(up)
	return function(i)
	local e, b, p, o, l, g, a, j, c, _, d, k, m
	o = 177
	while true do
		if o <= 5 then
			c = c(l, p)
			up[1].value = c
			return
		elseif o >= 6 and o <= 10 then
			b = b(k, d)
			o = ((b and (15)) or (152))
		elseif o >= 11 and o <= 15 then
			d = Enum
			k = d.Material
			b = k.ForceField
			e.Material = b
			o, k = (3450 / o), Color3
			b, m, k, d = k.fromRGB, 255, 150, 200
		elseif o >= 16 and o <= 83 then
			l = up[2].value
			p, c = fn_ue({i, h[1], j}), l.Heartbeat
			o, l, c = (68 - o), c, c.Connect
		elseif o == 84 then
			o = (o + 68)
			b(k, d)
		elseif o >= 85 and o <= 136 then
			c = up[1].value
			l, o, c = c, (16791 / o), c.Disconnect
		elseif o == 137 then
			c = up[1].value
			o = ((c and (o + (-50))) or (63))
		elseif o >= 138 and o <= 152 then
			a, e = c(l, p)
			p = a
			o = (((p == nil) and (137)) or (243))
		elseif o >= 153 and o <= 155 then
			c = {}
			j = c
			j = {value = j}
			p, l, o, c = i.value, i.value.GetDescendants, 247, pairs
		elseif o == 177 then
			_, g = 59, 17
			i = {value = i}
			j = (not i.value)
			o = ((j and (238)) or (155))
		elseif o >= 178 and o <= 193 then
			c(l)
			o = (((g < _) and (o + (-130))) or (243))
		elseif o >= 194 and o <= 237 then
			o, b = (314 - o), b(k, d, m)
			e.Color = b
			k = table
			k, d, b = j.value, e, k.insert
		elseif o == 238 then
			return
		elseif o == 239 then
			c, l, p = c(unpack(l))
			c, l, p = iter(c, l, p)
			a, e = c(l, p)
			p = a
			o = (((p == nil) and (32743 / o)) or (58077 / o))
		elseif o >= 240 and o <= 243 then
			k, o, d, b = e, 10, "BasePart", e.IsA
		elseif o >= 244 then
			o, l = 239, pack(l(p))
		else
			break
		end
	end
	end
end

fn_gd = function(up)
	return function(i)
	local a, c, k, j, d, e, g, l, n, m, b, o
	o = 237
	while true do
		if o <= 7 then
			o, j = 8, up[1].value
			j, c = j.Disconnect, j
		elseif o == 8 then
			j(c)
			j = nil
			up[1].value = j
			o = (((m <= g) and (1752 / o)) or (237))
		elseif o >= 9 and o <= 60 then
			n, a = j(c, l)
			l = n
			o = (((l == nil) and (o + 104)) or (246))
		elseif o >= 61 and o <= 63 then
			j, g, m = up[1].value, 154, 49
			o = ((j and (441 / o)) or (13797 / o))
		elseif o >= 64 and o <= 77 then
			j, c, l = j(unpack(c))
			j, c, l = iter(j, c, l)
			n, a = j(c, l)
			l = n
			o = (((l == nil) and (o + 87)) or (323 - o))
		elseif o >= 78 and o <= 96 then
			o, c = 77, pack(c(l))
		elseif o >= 97 and o <= 141 then
			return
		elseif o >= 142 and o <= 156 then
			k = Enum
			o, b = 240, k.Material
			e = b.Plastic
			a.Material = e
			b = Color3
			b, e = 255, b.fromRGB
			k = b
			d = k
		elseif o >= 157 and o <= 215 then
			return
		elseif o == 216 then
			e = e(b, k)
			o = ((e and (33696 / o)) or (12960 / o))
		elseif o >= 217 and o <= 236 then
			c, l, o, j = i.GetDescendants, i, (o + (-123)), pairs
		elseif o == 237 then
			j = (not i)
			o = ((j and (141)) or (63))
		elseif o >= 238 and o <= 240 then
			e = e(b, k, d)
			a.Color = e
			e = 0
			o, a.Transparency = (300 - o), e
		elseif o >= 241 then
			b, e, o, k = a, a.IsA, (53136 / o), "BasePart"
		else
			break
		end
	end
	end
end

fn_qb = function(up)
	return function()
	local n, q, o, l, e, g, a, b, r, _, m, i, d, c, k, j
	o = 42
	while true do
		if o <= 2 then
			i(j)
			i = up[3].value
			o = ((i and (158 - o)) or (238 / o))
		elseif o == 3 then
			l = "No character!"
			o = (((g >= q) and (354 / o)) or (136))
		elseif o >= 4 and o <= 5 then
			o, i = 234, i(j)
			j = up[15].value
			j, c = j.Destroy, j
		elseif o >= 6 and o <= 7 then
			e = "تم تشغيل الاختفاء"
			o = (((g <= q) and (186)) or (198))
		elseif o >= 8 and o <= 11 then
			o, r = 121, pack(r(a))
		elseif o == 12 then
			o = ((l and (o + 186)) or (o + 133))
		elseif o >= 13 and o <= 20 then
			l, a, e, o, b = up[16].value, {}, up[2].value, (163 - o), "notification"
		elseif o == 21 then
			a.Content = e
			e = 2
			a.Duration = e
			o, l, r = 242, l.Notify, l
		elseif o == 22 then
			o, b = (2882 / o), b(k, d)
		elseif o >= 23 and o <= 24 then
			o = (278 - o)
			k(d, m)
		elseif o >= 25 and o <= 31 then
			a(e)
			o = (((g > q) and (214)) or (199))
		elseif o >= 32 and o <= 34 then
			e = "Invisible enabled"
			o = (((n < _) and (163)) or (21))
		elseif o == 35 then
			l = l(r)
			c.Title = l
			a = _G
			a, r = "Arabic", a.SelectedLanguage
			l = (r == a)
			o = ((l and (o + 22)) or (o + 53))
		elseif o >= 36 and o <= 41 then
			_, r, n = 98, table, 133
			l, r, e = r.insert, up[9].value, up[12].value
			a, b = e.RenderStepped, fn_ye({h[1], h[19], c, j, h[11], h[17], h[4], h[6], i})
			a, o, e = a.Connect, 140, a
		elseif o == 42 then
			i = up[1].value
			o = ((i and (161)) or (166))
		elseif o >= 43 and o <= 45 then
			c = up[7].value
			j = c.HumanoidRootPart
			j.CFrame = i
			o = (((g >= q) and (290 - o)) or (6255 / o))
		elseif o == 46 then
			c(l, r)
			l = workspace
			o, c = 9, l.CurrentCamera
			c.CameraSubject = i.value
			l = {}
			c = l
			c = {value = c}
			l, r = pairs, up[15].value
			a, r = r, r.GetDescendants
		elseif o == 47 then
			o, m, d, k = 175, "BasePart", b, b.IsA
		elseif o >= 48 and o <= 49 then
			c = up[7].value
			o, j = (o + 138), c.HumanoidRootPart
			i = j.CFrame
			j, up[13].value, i = true, i, c
			i.Archivable = j
			j, i = i, i.Clone
		elseif o >= 50 and o <= 56 then
			i(j, c)
			o = (((g > l) and (245)) or (21))
		elseif o == 57 then
			o, l = (o + 31), "مافي شخصية!"
		elseif o == 58 then
			j, l = up[7].value, "HumanoidRootPart"
			o, c, j = 252, j, j.FindFirstChild
		elseif o >= 59 and o <= 60 then
			i = false
			up[1].value, i = i, up[14].value
			o = ((i and (8083 / o)) or (149))
		elseif o == 61 then
			r = r(a, e, b)
			l.BackgroundColor3 = r
			o, r = (81 - o), "ON"
			l.Text = r
		elseif o >= 62 and o <= 64 then
			b = b(k, d)
			o = ((b and (149 - o)) or (184))
		elseif o == 65 then
			c, l, r = c(unpack(l))
			c, l, r = iter(c, l, r)
			a, e = c(l, r)
			r = a
			o = (((r == nil) and (247)) or (261 - o))
		elseif o >= 66 and o <= 71 then
			return
		elseif o >= 72 and o <= 73 then
			o, j = (178 - o), j(c, l)
		elseif o >= 74 and o <= 82 then
			l(r, unpack(a))
			r = table
			r, e, l = up[9].value, up[4].value, r.insert
			a, b = e.JumpRequest, fn_xe({h[1], i, h[6]})
			o, a, e = (12792 / o), a.Connect, a
		elseif o >= 83 and o <= 84 then
			o, j = (255 - o), up[7].value
			r, c, i = Vector3, up[13].value, j.HumanoidRootPart
			r, a, l = 0, 25000, r.new
			e = r
		elseif o >= 85 and o <= 86 then
			b = false
			e.Anchored = b
			k, d = e.Name, "HumanoidRootPart"
			b = (k == d)
			e.CanCollide = b
			k, b = d, e.Name
			o = (((b == k) and (286 - o)) or (184))
		elseif o >= 87 and o <= 91 then
			o = ((l and (118)) or (3))
		elseif o >= 92 and o <= 93 then
			o, q, l, c, g = (8648 / o), 180, up[15].value, pairs, 91
			r, l = l, l.GetDescendants
		elseif o == 94 then
			o, l = 65, pack(l(r))
		elseif o >= 95 and o <= 97 then
			i(j)
			i = nil
			up[3].value = i
			o = (((g <= q) and (o + 142)) or (343 - o))
		elseif o == 98 then
			j = up[13].value
			o = ((j and (209)) or (o + 41))
		elseif o >= 99 and o <= 100 then
			j = j(c, l)
			j = {value = j}
			c = (not i.value)
			o = ((c and (13400 / o)) or (112))
		elseif o >= 101 and o <= 104 then
			i, j, c = i(j)
			i, j, c = iter(i, j, c)
			l, r = i(j, c)
			c = l
			o = (((c == nil) and (154)) or (133))
		elseif o == 105 then
			o = ((j and (244)) or (o + (-46)))
		elseif o >= 106 and o <= 110 then
			i(j, c)
			return
		elseif o >= 111 and o <= 117 then
			c = (not j.value)
			o = (((g > q) and (246 - o)) or (92))
		elseif o >= 118 and o <= 120 then
			c.Content = l
			l = 2
			c.Duration = l
			i, o, j = i.Notify, (228 - o), i
		elseif o == 121 then
			l, r, a = l(unpack(r))
			l, r, a = iter(l, r, a)
			e, b = l(r, a)
			a = e
			o = (((a == nil) and (4477 / o)) or (5687 / o))
		elseif o >= 122 and o <= 126 then
			b = b(k, d)
			o = ((b and (131)) or (23058 / o))
		elseif o >= 127 and o <= 131 then
			o = ((b and (136)) or (179))
		elseif o >= 132 and o <= 133 then
			o, e, a = (o + (-106)), r, r.Disconnect
		elseif o == 134 then
			o = ((c and (9514 / o)) or (226 - o))
		elseif o >= 135 and o <= 136 then
			o, k, b = 228, e, e.Destroy
		elseif o == 137 then
			i, c = up[14].value, Color3
			j, o, c = c.fromRGB, 226, 100
			r, l = c, c
		elseif o >= 138 and o <= 139 then
			j, c = up[10].value, up[7].value
			j.Character = c
			c = workspace
			l, j = up[7].value, c.CurrentCamera
			c = l.Humanoid
			j.CameraSubject = c
			o = (((n < _) and (198 - o)) or (57))
		elseif o >= 140 and o <= 142 then
			o, a = 82, pack(a(e, b))
		elseif o == 143 then
			e = e(b)
			a.Title = e
			k = _G
			k, b = "Arabic", k.SelectedLanguage
			e = (b == k)
			o = ((e and (o + (-136))) or (329 - o))
		elseif o >= 144 and o <= 145 then
			o, l = 198, "Invisible disabled"
		elseif o >= 146 and o <= 149 then
			l, g, c, r, o, i = up[2].value, 75, {}, "notification", (28310 / o), up[16].value
		elseif o >= 150 and o <= 155 then
			q, j, g = 176, {}, 91
			i = j
			i, up[9].value = up[15].value, i
			o = ((i and (317 - o)) or (59))
		elseif o == 156 then
			o, a = 165, pack(a(e, b))
		elseif o == 157 then
			i = up[3].value
			j, o, i = i, (15072 / o), i.Stop
		elseif o >= 158 and o <= 161 then
			o, i, q, g, j, _, n = (16744 / o), pairs, 44, 23, up[9].value, 127, 94
		elseif o == 162 then
			a, l = Color3, up[14].value
			e, o, r, b, a = 200, (9882 / o), a.fromRGB, 255, 0
		elseif o >= 163 and o <= 164 then
			o, i, j = 1, up[18].value, up[15].value
		elseif o == 165 then
			l(r, unpack(a))
			l = true
			up[1].value, l = l, up[14].value
			o = ((l and (26730 / o)) or (20))
		elseif o == 166 then
			_, j, n = 100, up[10].value, 205
			i = j.Character
			up[7].value = i
			j = up[7].value
			i = (not j)
			o = ((i and (334 - o)) or (58))
		elseif o >= 167 and o <= 168 then
			o = ((i and (380 - o)) or (8232 / o))
		elseif o >= 169 and o <= 171 then
			o, l = 229, l(r, a, e)
			j = (c + l)
			i.CFrame = j
		elseif o >= 172 and o <= 173 then
			o, l = 12, "تم إيقاف الاختفاء"
		elseif o >= 174 and o <= 175 then
			k = k(d, m)
			o = ((k and (218)) or (254))
		elseif o >= 176 and o <= 182 then
			o, b, d, k = 63, e.IsA, "BasePart", e
		elseif o == 183 then
			o, d, k, b = (o + (-161)), "Script", e, e.IsA
		elseif o == 184 then
			a, e = c(l, r)
			r = a
			o = (((r == nil) and (o + 63)) or (36064 / o))
		elseif o >= 185 and o <= 186 then
			o = ((e and (o + (-165))) or (5952 / o))
		elseif o == 187 then
			i = i(j)
			up[15].value = i
			i, j = up[15].value, "PhantomX_Ghost"
			i.Name = j
			j = workspace
			i.Parent = j
			j = up[6].value
			i = j.hideBody
			o = ((i and (84)) or (229))
		elseif o >= 188 and o <= 195 then
			l = l(r)
			c.Title = l
			a = _G
			a, r = "Arabic", a.SelectedLanguage
			l = (r == a)
			o = ((l and (363 - o)) or (o + (-178)))
		elseif o == 196 then
			o, b, k, d = 126, e.IsA, e, "LocalScript"
		elseif o >= 197 and o <= 198 then
			c.Content = l
			l = 2
			o, c.Duration = (10494 / o), l
			i, j = i.Notify, i
		elseif o == 199 then
			l, r = i(j, c)
			c = l
			o = (((c == nil) and (154)) or (o + (-66)))
		elseif o == 200 then
			o, b = (36800 / o), 1
			e.Transparency = b
		elseif o >= 201 and o <= 209 then
			c = up[7].value
			j, o, c = c.HumanoidRootPart, 139, up[13].value
			j.CFrame = c
		elseif o >= 210 and o <= 213 then
			i, l, o, g, r, c, q = up[16].value, up[2].value, (247 - o), 249, "notification", {}, 124
		elseif o >= 214 and o <= 217 then
			o, l, j = (o + (-141)), "HumanoidRootPart", up[7].value
			c, j = j, j.FindFirstChild
		elseif o == 218 then
			o, d = (5232 / o), table
			k, m, d = d.insert, b, c.value
		elseif o >= 219 and o <= 225 then
			o = (o + (-179))
			c(l)
			c, l, r = up[19].value, i.value, "Idle"
		elseif o == 226 then
			j = j(c, l, r)
			i.BackgroundColor3 = j
			o, j = (375 - o), "OFF"
			i.Text = j
		elseif o >= 227 and o <= 228 then
			b(k)
			o = (((n < _) and (13452 / o)) or (179))
		elseif o >= 229 and o <= 233 then
			q, j, g = 109, up[7].value, 235
			i, j = j.HumanoidRootPart, true
			i.Anchored = j
			i, c = up[15].value, "Humanoid"
			o, i, j = 240, i.FindFirstChild, i
		elseif o == 234 then
			j(c)
			j = nil
			up[15].value, j = j, up[7].value
			o = ((j and (214)) or (339 - o))
		elseif o >= 235 and o <= 238 then
			g, q, i = 20, 210, nil
			i, o, up[5].value = up[15].value, (o + (-233)), i
			j, i = i, i.GetPrimaryPartCFrame
		elseif o >= 239 and o <= 240 then
			i = i(j, c)
			o, i = 100, {value = i}
			l, j = "HumanoidRootPart", up[15].value
			c, j = j, j.FindFirstChild
		elseif o >= 241 and o <= 242 then
			o = 245
			l(r, a)
		elseif o >= 243 and o <= 244 then
			c = up[7].value
			c, j = false, c.HumanoidRootPart
			j.Anchored = c
			c = up[6].value
			j = c.tpOnClose
			o = ((j and (o + (-199))) or (98))
		elseif o == 245 then
			return
		elseif o >= 246 and o <= 247 then
			l, o, c = up[15].value, 225, up[8].value
		elseif o >= 248 and o <= 252 then
			j = j(c, l)
			o, i = 168, (not j)
		elseif o >= 253 then
			e, b = l(r, a)
			a = e
			o = (((a == nil) and (37)) or (301 - o))
		else
			break
		end
	end
	end
end

fn_vd = function(up)
	return function()
	local _, l, i, d, b, c, j, k, g, a, e
	_ = 68
	while true do
		if _ <= 52 then
			i = i(j)
			up[1].value = i
			i, j = up[1].value, "InvisibleGhostCircle"
			i.Name = j
			c = game
			j = c.CoreGui
			i.Parent = j
			_, j = 167, false
			i.ResetOnSpawn = j
			j = Instance
			j, i = "TextButton", j.new
		elseif _ == 53 then
			a(e, b)
			return
		elseif _ >= 54 and _ <= 59 then
			_ = (171 - _)
			a(e, b)
			e = up[2].value
			b, a = fn_of({c, l, g, h[2]}), e.InputChanged
			a, e = a.Connect, a
		elseif _ == 68 then
			k, d, i = 182, 90, up[1].value
			_ = ((i and (176)) or (87))
		elseif _ == 70 then
			_, j = 82, j(c, l, g, a)
			i.Size = j
			c = UDim2
			g, j, c, l = 0.8, c.new, 0.5, (-35)
			a = l
		elseif _ >= 71 and _ <= 82 then
			j = j(c, l, g, a)
			_, i.Position = 229, j
			c = Color3
			c, j = 100, c.fromRGB
			l, g = c, c
		elseif _ >= 83 and _ <= 87 then
			_, j = 43, Instance
			j, i = "ScreenGui", j.new
		elseif _ >= 88 and _ <= 111 then
			j = j(c, l, g)
			i.TextColor3 = j
			j = 16
			i.TextSize = j
			l = Enum
			c = l.Font
			j = c.GothamBold
			i.Font = j
			j = up[1].value
			i.Parent = j
			j = Instance
			i, _, j = j.new, (16224 / _), "UICorner"
		elseif _ == 112 then
			a(e, b)
			e = up[2].value
			_, a, b = (_ + (-59)), e.MouseButton1Click, up[3].value
			e, a = a, a.Connect
		elseif _ >= 113 and _ <= 139 then
			i(j)
			_ = (((k <= d) and (68)) or (87))
		elseif _ >= 140 and _ <= 166 then
			j = j(c, l)
			i.CornerRadius = j
			j = up[2].value
			i.Parent = j
			_, c = (313 - _), Instance
			j, c = c.new, "UIStroke"
		elseif _ == 167 then
			_, i = (_ + (-97)), i(j)
			up[2].value = i
			i, c = up[2].value, UDim2
			c, j, l = 0, c.new, 70
			g, a = c, l
		elseif _ >= 168 and _ <= 169 then
			i = i(j)
			c = UDim
			j, _, l, c = c.new, 140, 0, 1
		elseif _ >= 170 and _ <= 173 then
			j = j(c)
			_, c = (32351 / _), 3
			j.Thickness = c
			l = Color3
			l, c = 100, l.fromRGB
			g, a = l, l
		elseif _ >= 174 and _ <= 176 then
			i = up[1].value
			j, _, i = i, 132, i.Destroy
		elseif _ >= 177 and _ <= 187 then
			c = c(l, g, a)
			j.Color = c
			c = up[2].value
			j.Parent = c
			c = false
			c = {value = c}
			g, l = nil, nil
			l = {value = l}
			g = {value = g}
			e = up[2].value
			_, a, b = 59, e.InputBegan, fn_pf({c, l, h[2], g})
			e, a = a, a.Connect
		elseif _ >= 188 then
			j = j(c, l, g)
			_, i.BackgroundColor3 = 96, j
			j = "OFF"
			i.Text = j
			c = Color3
			c, j = 255, c.fromRGB
			l, g = c, c
		else
			break
		end
	end
	end
end

fn_qa = function(up)
	return function()
	local _, g, d, e, c, b
	_ = 109
	while true do
		if _ == 32 then
			_ = 40
			e(b)
			c, d, g, e = {}, up[2].value, "notification", up[1].value
		elseif _ == 40 then
			d = d(g)
			_, c.Title = 118, d
			g, d = "inviteCopied", up[2].value
		elseif _ == 109 then
			e, _, b = setclipboard, 32, "https://discord.gg/uRtbxxxrau"
		elseif _ == 118 then
			d = d(g)
			c.Content = d
			_, d = 174, 2
			c.Duration = d
			b, e = e, e.Notify
		elseif _ == 174 then
			e(b, c)
			return
		else
			break
		end
	end
	end
end

fn_Pd = function(up)
	return function()
	local b, c, j, i, e, d, g, _
	_ = 93
	while true do
		if _ == 14 then
			i, j = i(j)
			_ = ((i and 168) or (113))
		elseif _ >= 15 and _ <= 92 then
			_, g = (_ + 31), "?"
		elseif _ == 93 then
			b, i, j, _, e = 43, pcall, fn_Cf(), 14, 102
		elseif _ == 113 then
			c = "?"
			d = c
			return c, d
		elseif _ >= 114 and _ <= 116 then
			return d, g
		elseif _ == 127 then
			c = c(d, g)
			d = c.approximate_member_count
			_ = ((d and (160)) or (141))
		elseif _ >= 128 and _ <= 159 then
			d = "?"
			_ = (((e > b) and (22560 / _)) or (13113 / _))
		elseif _ == 160 then
			g = c.approximate_presence_count
			_ = ((g and (116)) or (_ + (-75)))
		elseif _ == 168 then
			g, c = j, up[1].value
			c, _, d = c.JSONDecode, 127, c
		else
			break
		end
	end
	end
end

fn_oc = function(up)
	return function()
	local _, e, l, j, k, d, i, a, g, c
	_ = 124
	while true do
		if _ == 2 then
			d, k = 92, 100
			_ = ((i and (202)) or (74))
		elseif _ == 34 then
			k = 218
			_ = ((g and (_ + 34)) or (119))
		elseif _ >= 35 and _ <= 73 then
			l.Title = g
			l.Content = i
			_, g = 134, 8
			l.Duration = g
			c, j = j, j.Notify
		elseif _ >= 74 and _ <= 85 then
			i = "If you're enjoying the script, don't forget to join our Discord server 💜"
			_ = (((k >= d) and (202)) or (2))
		elseif _ == 86 then
			g = "🕌 تذكير"
			_ = (((k < d) and (210)) or (120 - _))
		elseif _ >= 87 and _ <= 119 then
			_, g = 68, "💜 Reminder"
		elseif _ == 124 then
			_ = 198
		elseif _ >= 125 and _ <= 134 then
			j(c, l)
			_ = (((k < g) and (74)) or (198))
		elseif _ == 166 then
			i(j)
			c = _G
			j, c = c.SelectedLanguage, "Arabic"
			i = (j == c)
			_ = ((i and 210) or 2)
		elseif _ == 198 then
			j = task
			i, _, j = j.wait, 166, 600
		elseif _ >= 199 and _ <= 202 then
			j, l, k, e, d = up[1].value, {}, 127, _G, 45
			a, e = e.SelectedLanguage, "Arabic"
			g = (a == e)
			_ = ((g and (288 - _)) or (34))
		elseif _ == 210 then
			_, i = 2, "صلّ على النبي ﷺ 🤍\n\nإذا عجبك السكربت لا تنسى تدخل سيرفرنا بالديسكورد 💜"
		else
			break
		end
	end
	end
end

fn_Jb = function()
	return function()
	return
	end
end

fn_Mb = function(up)
	return function()
	local c, b, _, j, l, k, i, g, a
	_ = 225
	while true do
		if _ <= 74 then
			c.Content = l
			l = 2
			_, c.Duration = 198, l
			i, j = i.Notify, i
		elseif _ == 139 then
			_ = ((l and (74)) or (184))
		elseif _ == 184 then
			l = "Link copied"
			_ = (((b <= k) and (368 - _)) or (13616 / _))
		elseif _ == 187 then
			l = l(g)
			c.Title = l
			a = _G
			a, g = "Arabic", a.SelectedLanguage
			l = (g == a)
			_ = ((l and 188) or 139)
		elseif _ == 188 then
			_, l = 139, "تم نسخ الرابط"
		elseif _ >= 189 and _ <= 198 then
			i(j, c)
			return
		elseif _ == 225 then
			b, i, _, j, k = 191, setclipboard, 242, "https://discord.gg/uRtbxxxrau", 144
		elseif _ == 242 then
			_ = 187
			i(j)
			c, g, i, l = {}, "notification", up[1].value, up[2].value
		else
			break
		end
	end
	end
end

fn_Jd = function()
	return function()
	local a, m, e, c, i, l, j, d, n, b, _, k
	_ = 249
	while true do
		if _ <= 3 then
			k, i, b, m, d = 185, invGUI, 122, 157, 151
			_ = ((i and (188)) or (210))
		elseif _ >= 4 and _ <= 5 then
			i = autoReadyLoop
			j, _, i = i, 184, i.Disconnect
		elseif _ >= 6 and _ <= 12 then
			i(j)
			_ = (((b > k) and (_ + 131)) or (432 / _))
		elseif _ == 13 then
			_ = ((n and (128)) or (109))
		elseif _ >= 14 and _ <= 32 then
			_, i = 6, spinConn
			i, j = i.Disconnect, i
		elseif _ >= 33 and _ <= 43 then
			i()
			_ = (((d < m) and (221 - _)) or (32))
		elseif _ == 44 then
			i = autoReadyLoop
			_ = ((i and (220 / _)) or (252))
		elseif _ >= 45 and _ <= 46 then
			i(j)
			_ = (((b > k) and (_ + 103)) or (13))
		elseif _ == 47 then
			_ = (141 / _)
			i(j)
		elseif _ >= 48 and _ <= 58 then
			_ = (268 - _)
			i(j)
		elseif _ >= 59 and _ <= 64 then
			_ = ((i and (65)) or (214))
		elseif _ == 65 then
			i = nil
			_, bombLoop = 214, i
		elseif _ >= 66 and _ <= 69 then
			i = currDance
			_, j, i = (309 - _), i, i.Stop
		elseif _ >= 70 and _ <= 72 then
			i = AutoLava
			_ = ((i and (75)) or (253 - _))
		elseif _ >= 73 and _ <= 79 then
			_, i = (3000 / _), cleanupLava
		elseif _ == 80 then
			_ = 44
			i(j)
		elseif _ >= 81 and _ <= 85 then
			i, b, k = currDance, 187, 200
			_ = ((i and (69)) or (190))
		elseif _ == 86 then
			_ = (_ + 115)
			i(j)
		elseif _ >= 87 and _ <= 89 then
			i = CFloop
			_, i, j = (_ + 77), i.Disconnect, i
		elseif _ >= 90 and _ <= 94 then
			i = afGUI
			_, i, j = (251 - _), i.Destroy, i
		elseif _ == 95 then
			i = afGUI
			_ = ((i and (90)) or (_ + 21))
		elseif _ >= 96 and _ <= 109 then
			l, n = i(j, c)
			c = l
			_ = (((c == nil) and (235)) or (122 - _))
		elseif _ >= 110 and _ <= 111 then
			i(j)
			_ = (((b <= k) and (9879 / _)) or (196 - _))
		elseif _ >= 112 and _ <= 115 then
			_, i = 61, bombLoop
		elseif _ >= 116 and _ <= 127 then
			i = autoJoinConnection
			_ = ((i and (234)) or (44))
		elseif _ == 128 then
			e, _, a = n, (260 - _), n.Disconnect
		elseif _ >= 129 and _ <= 135 then
			a(e)
			_ = (((b > k) and (_ + (-47))) or (109))
		elseif _ == 136 then
			_, j, i = (33592 / _), antiLagConns, pairs
		elseif _ >= 137 and _ <= 147 then
			i = danceGUI
			_, j, i = 111, i, i.Destroy
		elseif _ == 148 then
			k, b, i = 176, 49, spinConn
			_ = ((i and (32)) or (220 - _))
		elseif _ >= 149 and _ <= 161 then
			i(j)
			_ = (((b >= k) and (277 - _)) or (29141 / _))
		elseif _ >= 162 and _ <= 165 then
			i = evaConn
			_, i, j = (7425 / _), i.Disconnect, i
		elseif _ == 166 then
			_ = (261 - _)
			i(j)
		elseif _ >= 167 and _ <= 181 then
			return
		elseif _ >= 182 and _ <= 184 then
			_ = 252
			i(j)
		elseif _ >= 185 and _ <= 188 then
			_, i = 58, invGUI
			i, j = i.Destroy, i
		elseif _ >= 189 and _ <= 190 then
			i = jumpConn
			_ = ((i and (_ + 4)) or (_ + (-187)))
		elseif _ >= 191 and _ <= 194 then
			_, i = 47, jumpConn
			i, j = i.Disconnect, i
		elseif _ >= 195 and _ <= 201 then
			i = CFloop
			_ = ((i and (89)) or (95))
		elseif _ >= 202 and _ <= 213 then
			i = antiLagA
			_ = ((i and (346 - _)) or (_ + 25))
		elseif _ == 214 then
			b, i, k = 20, SmartE, 3
			_ = ((i and (50932 / _)) or (72))
		elseif _ >= 215 and _ <= 217 then
			_, i = 86, spConn
			j, i = i, i.Disconnect
		elseif _ >= 218 and _ <= 234 then
			_, i = 80, autoJoinConnection
			i, j = i.Disconnect, i
		elseif _ >= 235 and _ <= 237 then
			i = EnemyD
			_ = ((i and (26790 / _)) or (296 - _))
		elseif _ == 238 then
			i = evaConn
			_ = ((i and (165)) or (386 - _))
		elseif _ >= 239 and _ <= 246 then
			i(j)
			_ = (((b < k) and (190)) or (89))
		elseif _ == 247 then
			i, j, c = i(j)
			i, j, c = iter(i, j, c)
			l, n = i(j, c)
			c = l
			_ = (((c == nil) and (482 - _)) or (3211 / _))
		elseif _ == 249 then
			i, b, k = spConn, 171, 84
			_ = ((i and (217)) or (201))
		elseif _ >= 250 then
			k, i, b = 96, danceGUI, 136
			_ = ((i and (137)) or (21420 / _))
		else
			break
		end
	end
	end
end

fn_sb = function(up)
	return function()
	local i, _, k, j, c, g, l, b, a
	_ = 197
	while true do
		if _ <= 10 then
			l = "تم نسخ يوزر المطور"
			_ = (((b >= k) and (240 / _)) or (151 - _))
		elseif _ == 24 then
			_ = ((l and (141)) or 219)
		elseif _ == 62 then
			l = l(g)
			c.Title = l
			a = _G
			g, a = a.SelectedLanguage, "Arabic"
			l = (g == a)
			_ = ((l and (10)) or 24)
		elseif _ == 141 then
			c.Content = l
			_, l = 172, 2
			c.Duration = l
			i, j = i.Notify, i
		elseif _ == 172 then
			i(j, c)
			return
		elseif _ == 197 then
			k, b, _, j, i = 6, 147, 223, "swightx2", setclipboard
		elseif _ == 219 then
			_, l = 141, "Developer username copied"
		elseif _ == 223 then
			_ = 62
			i(j)
			c, l, i, g = {}, up[2].value, up[1].value, "notification"
		else
			break
		end
	end
	end
end

fn_Ee = function(up)
	return function()
	local c, g, e, b, d, _
	_ = 210
	while true do
		if _ <= 48 then
			_ = (285 - _)
		elseif _ >= 49 and _ <= 60 then
			c = c(d, g)
			c = {value = c}
			_ = ((c.value and (71)) or (48))
		elseif _ == 61 then
			b, _, c, d = e.FindFirstChild, (4880 / _), e, "Arena"
		elseif _ >= 62 and _ <= 71 then
			g, _, d = fn_Fe({c}), 236, pcall
		elseif _ >= 72 and _ <= 80 then
			b = b(c, d)
			_ = ((b and (175)) or (317 - _))
		elseif _ >= 81 and _ <= 135 then
			_, c, e = 165, "Remotes", up[2].value
			e, b = e.FindFirstChild, e
		elseif _ >= 136 and _ <= 165 then
			e = e(b, c)
			_ = ((e and (61)) or (_ + 72))
		elseif _ >= 166 and _ <= 174 then
			return
		elseif _ == 175 then
			_, c, d, g = 53, b.FindFirstChild, b, "Ready"
		elseif _ == 210 then
			b = up[1].value
			e = (not b)
			_ = ((e and (173)) or (135))
		elseif _ >= 211 and _ <= 236 then
			_ = (284 - _)
			d(g)
		elseif _ >= 237 then
			return
		else
			break
		end
	end
	end
end

fn_te = function(up)
	return function()
	local e, c, b, _
	_ = 104
	while true do
		if _ == 2 then
			_, b = 167, table
			e, b, c = b.remove, up[1].value, 1
		elseif _ == 49 then
			b = up[1].value
			b, e = 0, (#b)
			_ = (((e > b) and 2) or 239)
		elseif _ == 103 then
			b(c)
			c = task
			_, b, c = 117, c.wait, 0.05
		elseif _ == 104 then
			_ = 49
		elseif _ == 117 then
			_ = 49
			b(c)
		elseif _ == 167 then
			e = e(b, c)
			_, c, b = 103, e, pcall
		elseif _ == 239 then
			e = false
			up[2].value = e
			return
		else
			break
		end
	end
	end
end

fn_De = function(up)
	return function()
	local _, e, b
	_ = 141
	while true do
		if _ == 141 then
			e, _, b = up[1].value, 238, up[2].value
		elseif _ == 238 then
			e(b)
			return
		else
			break
		end
	end
	end
end

fn_Qe = function(up)
	return function()
	local _, e, b, c
	_ = 82
	while true do
		if _ == 63 then
			e(b, c)
			return
		elseif _ == 82 then
			b = up[1].value
			_, c, e = 63, true, b.AutoPassBombToggle
			e, b = e.Set, e
		else
			break
		end
	end
	end
end

fn_Pe = function(up)
	return function()
	local b, c, e, _
	_ = 123
	while true do
		if _ == 123 then
			b = up[1].value
			e, _, c = b.BombEvasionToggle, 213, true
			b, e = e, e.Set
		elseif _ == 213 then
			e(b, c)
			return
		else
			break
		end
	end
	end
end

fn_Ie = function(up)
	return function()
	local m, e, i, n, b, d, j, l, c, a, k, _
	_ = 61
	while true do
		if _ <= 7 then
			i = "idle"
			up[4].value, i = i, nil
			up[3].value = i
			_ = (((d < m) and (427 / _)) or (41))
		elseif _ >= 8 and _ <= 42 then
			i, d, _, m = up[5].value, 64, (4100 / _), 187
		elseif _ == 43 then
			i(j)
			_ = (((d <= m) and (192 - _)) or (_ + 134))
		elseif _ == 44 then
			a = up[3].value
			_ = ((a and (5984 / _)) or (_ + 120))
		elseif _ >= 45 and _ <= 57 then
			j, i, d, m = "in_match", up[4].value, 169, 6
			_ = (((i == j) and (7)) or (_ + (-6)))
		elseif _ == 58 then
			return
		elseif _ == 61 then
			j, m, d = up[1].value, 120, 103
			i = (not j)
			_ = ((i and (58)) or (165))
		elseif _ == 62 then
			i = i()
			_ = ((i and (_ + 181)) or (47))
		elseif _ >= 63 and _ <= 90 then
			a(e)
			_ = (((d <= m) and (_ + 48)) or (58))
		elseif _ >= 91 and _ <= 94 then
			a = "searching"
			e, _, up[4].value = task, 90, a
			e, a = fn_Je({h[6], h[2], h[4], h[3], h[7]}), e.spawn
		elseif _ >= 95 and _ <= 100 then
			i, j, c, l, n = i()
			_ = ((i and (192)) or (281 - _))
		elseif _ >= 101 and _ <= 135 then
			a(e, b, k)
			_ = (((d < m) and (282 - _)) or (281 - _))
		elseif _ == 136 then
			a, _, k, b, e = up[7].value, 117, l, c, j
		elseif _ >= 137 and _ <= 138 then
			return
		elseif _ >= 139 and _ <= 149 then
			return
		elseif _ >= 150 and _ <= 164 then
			return
		elseif _ == 165 then
			_, i = (10230 / _), up[9].value
		elseif _ >= 166 and _ <= 177 then
			_, i = 43, "in_match"
			up[4].value, j = i, task
			i, j = j.spawn, fn_Ke({h[8]})
		elseif _ >= 178 and _ <= 191 then
			a, e = up[4].value, "idle"
			_ = (((a == e) and (275 - _)) or (319 - _))
		elseif _ == 192 then
			m, d, a = 66, 244, (not n)
			_ = ((a and (8448 / _)) or (31488 / _))
		elseif _ >= 193 then
			i, j = up[4].value, "in_match"
			_ = (((i ~= j) and (43011 / _)) or (149))
		else
			break
		end
	end
	end
end

fn_ze = function(up)
	return function()
	local c, g, _, a, e, d, i, j
	_ = 3
	while true do
		if _ == 3 then
			i, j = 1, 15
			c = i
			_ = (((j ~= j) and (4)) or (50))
		elseif _ == 4 then
			return
		elseif _ >= 5 and _ <= 34 then
			_ = (((i > j) and (_ + (-17))) or (2394 / _))
		elseif _ == 35 then
			_ = 94
			d(g, a, e)
			a = up[1].value
			a, e, g = up[2].value, 1, a.HumanoidRootPart
		elseif _ >= 36 and _ <= 61 then
			_ = (((c > 0) and (71 - _)) or (164 - _))
		elseif _ == 62 then
			d, _, a = firetouchinterest, 35, up[1].value
			a, g, e = up[2].value, a.HumanoidRootPart, 0
		elseif _ >= 63 and _ <= 113 then
			_ = 142
			d(g, a, e)
		elseif _ >= 114 and _ <= 122 then
			_ = (((c ~= c) and (228)) or (257 - _))
		elseif _ == 123 then
			_ = (((c ~= c) and (_ + (-119))) or (185 - _))
		elseif _ >= 124 and _ <= 142 then
			i = (i + c)
			_ = (((c > 0) and (170)) or (217))
		elseif _ == 143 then
			_ = (((c <= 0) and (_ + 85)) or (_ + (-81)))
		elseif _ >= 144 and _ <= 170 then
			_ = (((i > j) and (4)) or (387 - _))
		elseif _ >= 171 and _ <= 188 then
			_ = (((i < j) and (4)) or (311 - _))
		elseif _ >= 189 and _ <= 217 then
			_ = (((c <= 0) and (_ + (-29))) or (26691 / _))
		elseif _ >= 218 then
			_ = (((i < j) and (912 / _)) or (_ + (-166)))
		else
			break
		end
	end
	end
end

fn_Hf = function(up)
	return function(i)
	local j, k, g, l, b, _, c, a
	_ = 240
	while true do
		if _ <= 17 then
			_, j, c = (1078 / _), up[1].value, i.value
		elseif _ == 18 then
			b, k = 201, 239
			_ = ((j and (14)) or (32))
		elseif _ >= 19 and _ <= 76 then
			return
		elseif _ == 77 then
			j(c)
			_, l, j = 123, fn_Jf({i, h[2]}), i.value.Changed
			j, c = j.Connect, j
		elseif _ >= 78 and _ <= 122 then
			a, c = Enum, i.value.UserInputType
			g = a.UserInputType
			l = g.Touch
			j = (c == l)
			_ = (((b <= k) and (_ + (-88))) or (120 - _))
		elseif _ == 123 then
			j(c, l)
			_ = (((b < k) and (3936 / _)) or (18))
		elseif _ == 240 then
			b, k = 37, 119
			i = {value = i}
			c, a = i.value.UserInputType, Enum
			g = a.UserInputType
			l = g.MouseButton1
			j = (c == l)
			_ = ((j and (18)) or (106))
		else
			break
		end
	end
	end
end

fn_Ff = function(up)
	return function(i)
	local e, a, b, k, n, l, j, _, d, c
	_ = 241
	while true do
		if _ <= 153 then
			l, c = up[2].value, i.Position
			j, n, c = (c - l), UDim2, up[4].value
			e, l = up[5].value, n.new
			a = e.X
			n, k = a.Scale, e
			b = k.X
			b, e = j.X, b.Offset
			_, b, a = (25398 / _), k.Y, (e + b)
			e, d = b.Scale, k
			k = d.Y
			k, b = j.Y, k.Offset
			b = (b + k)
		elseif _ >= 154 and _ <= 240 then
			l = l(n, a, e, b)
			c.Position = l
			l = c
			c = l.Position
			up[3].value = c
			return
		elseif _ == 241 then
			j = up[1].value
			_ = ((j and (253)) or (153))
		elseif _ >= 242 then
			return
		else
			break
		end
	end
	end
end

fn_Ef = function(up)
	return function(e)
	local b, c, _
	_ = 212
	while true do
		if _ <= 56 then
			return
		elseif _ >= 57 and _ <= 171 then
			b = true
			b, up[2].value = e.Position, b
			c, up[4].value = up[3].value, b
			b = c.Position
			up[5].value = b
			return
		elseif _ == 212 then
			b = up[1].value
			_ = ((b and (56)) or (171))
		else
			break
		end
	end
	end
end

fn_Gf = function(up)
	return function()
	local e
	e = false
	up[1].value = e
	return
	end
end

fn_Df = function(up)
	return function()
	local n, g, a, c, e, d, b, k, l, i, m, o, j
	o = 43
	while true do
		if o <= 1 then
			o, i = 139, i(j, c, l, n)
			j, i = i, i.Play
		elseif o >= 2 and o <= 7 then
			i.Text = j
			c, o, i, n = up[6].value, (1722 / o), up[4].value, TweenInfo
			l, n = n.new, 0.5
		elseif o >= 8 and o <= 16 then
			m, i, l, d = 244, up[2].value, _G, 100
			c, l = l.SelectedLanguage, "Arabic"
			j = (c == l)
			o = ((j and (o + 111)) or (450 / o))
		elseif o == 17 then
			o, i = (1071 / o), i(j, c, l, n)
			j, i = i, i.Play
		elseif o == 43 then
			j = up[1].value
			i = (not j)
			up[1].value = i
			i = up[1].value
			o = ((i and (10)) or (44))
		elseif o == 44 then
			l, m, i, d = _G, 231, up[2].value, 120
			l, c = "Arabic", l.SelectedLanguage
			j = (c == l)
			o = ((j and (180)) or (164))
		elseif o == 45 then
			g, d, m = 214, 6, 130
			o = ((j and (111)) or (179))
		elseif o >= 46 and o <= 107 then
			i(j)
			i = nil
			o, i, up[3].value = 182, false, i
			up[7].value, up[5].value = i, i
		elseif o == 108 then
			a = a(e, b, k)
			n.BackgroundColor3 = a
			i, o, j = i.Create, 1, i
		elseif o >= 109 and o <= 111 then
			i.Text = j
			c, i, n = up[6].value, up[4].value, TweenInfo
			o, l, n = (259 - o), n.new, 0.5
		elseif o >= 112 and o <= 121 then
			j = "🔄 الأوتو: شغال"
			o = (((d > m) and (131 - o)) or (45))
		elseif o >= 122 and o <= 139 then
			i(j)
			o = (((d >= e) and (25298 / o)) or (44))
		elseif o >= 140 and o <= 148 then
			o, l = 108, l(n)
			e, n = Color3, {}
			e, b, a, k = 0, 180, e.fromRGB, 255
		elseif o >= 149 and o <= 152 then
			a = a(e, b, k)
			o, n.BackgroundColor3 = 17, a
			i, j = i.Create, i
		elseif o >= 153 and o <= 164 then
			m, d = 123, 118
			o = ((j and (7)) or (205))
		elseif o >= 165 and o <= 179 then
			j = "🔄 Auto: Running"
			o = (((m >= g) and (o + (-172))) or (111))
		elseif o >= 180 and o <= 181 then
			j = "🔄 الأوتو: متوقف"
			o = (((d > m) and (43)) or (164))
		elseif o == 182 then
			return
		elseif o >= 183 and o <= 205 then
			j = "🔄 Auto: Stopped"
			o = (((d < m) and (7)) or (249 - o))
		elseif o >= 206 then
			l = l(n)
			e, n = Color3, {}
			o, e, a, b = 152, 255, e.fromRGB, 60
			k = b
		else
			break
		end
	end
	end
end

fn_If = function(up)
	return function(i)
	local g, a, c, _, l, b, k, j
	_ = 157
	while true do
		if _ <= 57 then
			k, b = 119, 64
			_ = ((j and (252)) or (168))
		elseif _ == 58 then
			c, a = i.UserInputType, Enum
			g = a.UserInputType
			_, l = (60 - _), g.Touch
			j = (c == l)
		elseif _ >= 59 and _ <= 109 then
			c, a = i.UserInputType, Enum
			g = a.UserInputType
			l = g.MouseMovement
			j = (c == l)
			_ = ((j and (218 / _)) or (58))
		elseif _ >= 110 and _ <= 147 then
			j(c)
			_ = (((b > k) and (16023 / _)) or (_ + 21))
		elseif _ == 157 then
			j = up[1].value
			_ = ((j and (109)) or (2))
		elseif _ == 168 then
			return
		elseif _ >= 169 then
			_, j, c = (37044 / _), up[2].value, i
		else
			break
		end
	end
	end
end

fn_nf = function(up)
	return function()
	local e, _, c, b
	_ = 108
	while true do
		if _ <= 21 then
			return
		elseif _ >= 22 and _ <= 86 then
			e = e()
			_ = ((e and (202)) or (21))
		elseif _ >= 87 and _ <= 107 then
			_, e = 188, e(b)
		elseif _ == 108 then
			e = false
			up[1].value, e = e, up[2].value
			_ = ((e and (153)) or (188))
		elseif _ >= 109 and _ <= 153 then
			e, b = up[4].value, up[8].value
			_, b = (13311 / _), b.Character
		elseif _ >= 154 and _ <= 188 then
			_ = ((e and (383 - _)) or (21))
		elseif _ >= 189 and _ <= 201 then
			_, b = (46020 / _), tick
		elseif _ == 202 then
			_, up[6].value = 21, e
		elseif _ >= 203 then
			b = b()
			_, c = (8732 / _), up[5].value
			e = (b + c)
			e, up[3].value = up[7].value, e
		else
			break
		end
	end
	end
end

fn_be = function(up)
	return function(e)
	local d, c, b, _
	_ = 227
	while true do
		if _ == 207 then
			b(c, d)
			return
		elseif _ == 227 then
			_, c, b, d = 207, e, up[1].value, up[2].value
		else
			break
		end
	end
	end
end

fn_zf = function(up)
	return function()
	local i, a, e, j, g, c, _, d
	_ = 4
	while true do
		if _ == 4 then
			e, i, _, j, c = 125, up[1].value, 192, up[2].value, true
		elseif _ == 19 then
			g = g(a)
			_, d.Title = 194, g
			a, g = "skinResetSuccess", up[3].value
		elseif _ == 192 then
			i = i(j, c)
			_ = ((i and 245) or (250))
		elseif _ == 194 then
			_, g = 204, g(a)
			d.Content = g
			g = 3
			d.Duration = g
			c, j = j, j.Notify
		elseif _ == 204 then
			j(c, d)
			_ = (((e < g) and (4)) or 250)
		elseif _ == 245 then
			_, j, g, a, d = 19, up[4].value, up[3].value, "notification", {}
		elseif _ == 250 then
			return
		else
			break
		end
	end
	end
end

fn_gf = function(up)
	return function(i)
	local a, j, g, d, c, _
	_ = 47
	while true do
		if _ <= 3 then
			_, j = (69 - _), false
			up[1].value = j
		elseif _ >= 4 and _ <= 46 then
			_ = ((j and (49 - _)) or (3036 / _))
		elseif _ == 47 then
			c, a = i.UserInputType, Enum
			g = a.UserInputType
			d = g.Touch
			j = (c == d)
			_ = ((j and (46)) or (170))
		elseif _ == 66 then
			return
		elseif _ >= 67 then
			a, c = Enum, i.UserInputType
			g = a.UserInputType
			_, d = (_ + (-124)), g.MouseButton1
			j = (c == d)
		else
			break
		end
	end
	end
end

fn_ff = function(up)
	return function(i)
	local a, b, e, p, k, g, _, o, d, l, c, j
	o = 89
	while true do
		if o <= 45 then
			l, c = up[2].value, i.Position
			j, c, p = (c - l), up[4].value, UDim2
			l, e = p.new, up[3].value
			a = e.X
			p, k = a.Scale, e
			b = k.X
			e, b = b.Offset, j.X
			a, o, b = (e + b), (111 - o), k.Y
			e, d = b.Scale, k
			k = d.Y
			b, k = k.Offset, j.Y
			b = (b + k)
		elseif o >= 46 and o <= 66 then
			l = l(p, a, e, b)
			c.Position = l
			o = (((g < _) and (5874 / o)) or (199))
		elseif o >= 67 and o <= 77 then
			a, c = Enum, i.UserInputType
			p = a.UserInputType
			o, l = (o + 5), p.MouseMovement
			j = (c == l)
		elseif o == 78 then
			o = ((j and (45)) or (199))
		elseif o == 89 then
			_, g, j = 128, 236, up[1].value
			o = ((j and (203)) or (78))
		elseif o == 199 then
			return
		elseif o >= 200 then
			c, a = i.UserInputType, Enum
			p = a.UserInputType
			l = p.Touch
			j = (c == l)
			o = ((j and (78)) or (276 - o))
		else
			break
		end
	end
	end
end

fn_hf = function(up)
	return function(i)
	local g, k, a, c, l, b, _, j
	_ = 98
	while true do
		if _ == 98 then
			c, a, b, k = i.UserInputType, Enum, 23, 97
			g = a.UserInputType
			l = g.Touch
			j = (c == l)
			_ = ((j and (206)) or (193))
		elseif _ >= 99 and _ <= 165 then
			return
		elseif _ >= 166 and _ <= 192 then
			j = true
			up[1].value, j = j, i.Position
			up[2].value, c = j, up[3].value
			j = c.Position
			up[4].value = j
			_ = (((b < k) and (193)) or (157))
		elseif _ == 193 then
			a, c = Enum, i.UserInputType
			g = a.UserInputType
			l = g.MouseButton1
			j = (c == l)
			_ = (((b > k) and (18914 / _)) or (_ + 13))
		elseif _ >= 194 then
			k, b = 59, 75
			_ = ((j and (166)) or (157))
		else
			break
		end
	end
	end
end

fn_Ae = function(up)
	return function(e)
	local d, c, _, b
	_ = 183
	while true do
		if _ <= 42 then
			return
		elseif _ >= 43 and _ <= 112 then
			_, c, b, d = (_ + 119), e, e.IsA, "Clothing"
		elseif _ == 113 then
			_, b, c = (_ + 43), e.Clone, e
		elseif _ >= 114 and _ <= 156 then
			b = b(c)
			c = up[1].value
			b.Parent = c
			return b
		elseif _ == 183 then
			b = e
			_ = ((b and (108)) or (240))
		elseif _ >= 184 and _ <= 227 then
			_, b = 240, b(c, d)
		elseif _ >= 228 then
			_ = ((b and (_ + (-127))) or (42))
		else
			break
		end
	end
	end
end

fn_xf = function(up)
	return function(i)
	local c, j, d, e, a, _
	_ = 91
	while true do
		if _ == 4 then
			j()
			_ = (((a < e) and (67)) or (91))
		elseif _ == 31 then
			_, c = 4, task
			j = c.wait
		elseif _ >= 32 and _ <= 66 then
			_, j, c = 99, up[3].value, i
		elseif _ >= 67 and _ <= 76 then
			c, _, j, d = i, (315 - _), i.FindFirstChild, "HumanoidRootPart"
		elseif _ == 77 then
			_ = ((j and (188)) or (137 - _))
		elseif _ == 91 then
			e, _, a = 231, 31, 62
		elseif _ >= 92 and _ <= 166 then
			j(c)
			_ = (((a < e) and (327 - _)) or (280 - _))
		elseif _ >= 167 and _ <= 180 then
			a, c, _, e = 136, task, (_ + 70), 242
			j, c = c.wait, 0.5
		elseif _ == 181 then
			d, c = 0, up[2].value
			_, j = 77, (c > d)
		elseif _ >= 182 and _ <= 207 then
			j, _, c = up[4].value, 208, i
		elseif _ == 208 then
			_ = (_ + 20)
			j(c)
		elseif _ >= 209 and _ <= 236 then
			return
		elseif _ == 237 then
			j(c)
			j = up[1].value
			_ = ((j and (_ + (-56))) or (314 - _))
		elseif _ >= 238 then
			j = j(c, d)
			_ = ((j and (167)) or (31))
		else
			break
		end
	end
	end
end

fn_tf = function(up)
	return function()
	local w, r, y, c, u, g, o, m, A, a, i, x, t, l, n, j, q, s, p, d, v, _, f, k, e
	o = 173
	while true do
		if o <= 5 then
			o, i = (605 / o), tick
		elseif o >= 6 and o <= 13 then
			up[4].value, j, m, o, c, n = i, ipairs, 255, (o + 225), up[6].value, 216
			c, t = c.GetPlayers, c
		elseif o >= 14 and o <= 29 then
			p = "_Visual"
			o, p, v, _ = (3798 / o), (q .. p), s.FindFirstChild, s
		elseif o == 30 then
			u, d, x = u(d)
			u, d, x = iter(u, d, x)
			g, q = u(d, x)
			x = g
			o = (((x == nil) and (177)) or (48 - o))
		elseif o == 31 then
			return
		elseif o >= 32 and o <= 41 then
			return
		elseif o >= 42 and o <= 47 then
			a, f, p = 154, 179, (not v)
			o = ((p and (235)) or (9729 / o))
		elseif o >= 48 and o <= 63 then
			u = s
			o = ((u and (149)) or (151))
		elseif o == 64 then
			u, o, d = ipairs, (1920 / o), up[5].value
		elseif o >= 65 and o <= 79 then
			g, q = u(d, x)
			x = g
			o = (((x == nil) and (177)) or (18))
		elseif o >= 80 and o <= 84 then
			d, u, o, A = "Humanoid", s, (o + 63), s.FindFirstChildOfClass
		elseif o >= 85 and o <= 120 then
			return
		elseif o == 121 then
			i = i()
			c = up[4].value
			j, c = (i - c), 0.5
			o = (((j < c) and (31)) or (134 - o))
		elseif o >= 122 and o <= 131 then
			s = y.Character
			A = s
			o = ((A and (o + (-41))) or (6875 / o))
		elseif o == 132 then
			x, d = 0, A.Health
			o, u = 199, (d > x)
		elseif o >= 133 and o <= 138 then
			_ = _(p, e)
			o = ((_ and (185 - o)) or (79))
		elseif o == 139 then
			j, c = up[2].value, 0
			i = (j == c)
			o = (((n > c) and (o + 84)) or (5))
		elseif o >= 140 and o <= 141 then
			j, c, t = j(unpack(c))
			j, c, t = iter(j, c, t)
			r, y = j(c, t)
			t = r
			o = (((t == nil) and (182 - o)) or (301 - o))
		elseif o >= 142 and o <= 147 then
			o, A = (202 - o), A(u, d)
		elseif o >= 148 and o <= 149 then
			u = A
			o = (((n <= m) and (151)) or (o + 86))
		elseif o >= 150 and o <= 151 then
			o = ((u and (283 - o)) or (199))
		elseif o == 152 then
			l = v.Weld
			o, e = (335 - o), l.Part0
			p = (e ~= _)
		elseif o >= 153 and o <= 157 then
			p(e)
			l, e, p, w, o, k = q, _, up[7].value, s, (328 - o), s
		elseif o >= 158 and o <= 160 then
			s = up[3].value
			o = (((y ~= s) and (125)) or (o + 17))
		elseif o >= 161 and o <= 171 then
			p(e, l, k, w)
			o = (((a <= f) and (79)) or (183))
		elseif o == 172 then
			o = 79
			p(e, l, k, w)
		elseif o == 173 then
			j, n = up[1].value, 5
			i = (not j)
			o = ((i and (223)) or (139))
		elseif o >= 174 and o <= 182 then
			r, y = j(c, t)
			t = r
			o = (((t == nil) and (41)) or (160))
		elseif o >= 183 and o <= 198 then
			o = ((p and (o + 43)) or (79))
		elseif o == 199 then
			o = ((u and (64)) or (35223 / o))
		elseif o >= 200 and o <= 207 then
			e, o, k, l = v.FindFirstChild, (52785 / o), "Weld", v
		elseif o >= 208 and o <= 222 then
			v = v(_, p)
			o, p, _, e = 138, s, s.FindFirstChild, q
		elseif o >= 223 and o <= 225 then
			o = ((i and (109)) or (1115 / o))
		elseif o == 226 then
			o, p, e = (o + (-69)), v.Destroy, v
		elseif o >= 227 and o <= 235 then
			l, o, k, w, p, e = q, (40420 / o), s, s, up[7].value, _
		elseif o >= 236 and o <= 238 then
			o, c = 141, pack(c(t))
		elseif o >= 239 then
			e = e(l, k)
			p = (not e)
			o = ((p and (183)) or (152))
		else
			break
		end
	end
	end
end

fn_uf = function(up)
	return function(e)
	local c, b
	c, b = nil, up[1].value
	b[e] = c
	return
	end
end

fn_ie = function(up)
	return function(i)
	local d, b, c, a, _
	_ = 40
	while true do
		if _ == 40 then
			c, b = up[2].value, up[1].value
			_ = (((b == c) and (255)) or (54))
		elseif _ >= 41 and _ <= 116 then
			a, c = 196, up[4].value
			b = (not c)
			_ = ((b and (193)) or (8856 / _))
		elseif _ >= 117 and _ <= 125 then
			c = task
			b, _, c = c.wait, 126, 0.5
		elseif _ == 126 then
			_ = 127
			b(c)
			b, c = up[3].value, i
		elseif _ == 127 then
			_ = (303 - _)
			b(c)
		elseif _ >= 128 and _ <= 175 then
			d, c = 0, up[5].value
			b = (c == d)
			_ = (((a <= d) and (255)) or (31652 / _))
		elseif _ == 176 then
			return
		elseif _ >= 177 and _ <= 193 then
			_ = ((b and (117)) or (33968 / _))
		elseif _ >= 194 then
			return
		else
			break
		end
	end
	end
end

fn_Oe = function(up)
	return function()
	local i, _, g, d, j, e, b, c
	_ = 246
	while true do
		if _ == 7 then
			c, e, b = (not i), 142, 125
			_ = ((c and 225) or 37)
		elseif _ == 37 then
			g = up[1].value
			d = g.Character
			c = (i ~= d)
			_ = (((e < b) and 253) or (225))
		elseif _ >= 38 and _ <= 115 then
			_, d = (_ + 150), 3
			c = (j < d)
		elseif _ == 116 then
			_ = 227
			c(d)
		elseif _ >= 117 and _ <= 130 then
			d, _, c = i, 116, up[2].value
		elseif _ >= 131 and _ <= 199 then
			d = task
			c, _, d = d.wait, (26800 / _), 0.2
		elseif _ == 200 then
			c(d)
			c = 0.2
			j, c = (j + c), up[1].value
			i = c.Character
			_ = (((e >= d) and (7)) or (253))
		elseif _ >= 201 and _ <= 224 then
			_ = ((i and (130)) or (_ + 10))
		elseif _ == 225 then
			e = 110
			_ = ((c and (103)) or (253))
		elseif _ >= 226 and _ <= 227 then
			return
		elseif _ == 246 then
			_, j = 7, up[1].value
			j, i = 0, j.Character
		elseif _ == 253 then
			_ = ((c and (134)) or (217))
		else
			break
		end
	end
	end
end

fn_We = function(up)
	return function()
	local i, j, a, d, b, l, k, _, c, e
	_ = 76
	while true do
		if _ <= 1 then
			l, j = up[3].value, up[1].value
			_, c = (119 - _), l[i]
			j.BackgroundTransparency = c
		elseif _ >= 2 and _ <= 4 then
			i = i(j, c)
			_ = (((a <= e) and (201 - _)) or (220))
		elseif _ >= 5 and _ <= 6 then
			_ = ((i and (1146 / _)) or (_ + 168))
		elseif _ == 7 then
			a, e = 19, 177
			_ = ((i and (145)) or (235 - _))
		elseif _ >= 8 and _ <= 12 then
			i = i(j, c)
			_ = ((i and (2172 / _)) or (35))
		elseif _ >= 13 and _ <= 28 then
			c = up[3].value
			j, c = c[i], nil
			_ = (((j ~= c) and (1)) or (118))
		elseif _ == 29 then
			i, j = up[1].value, up[2].value
			_ = ((j and (5626 / _)) or (220))
		elseif _ >= 30 and _ <= 35 then
			c, i = "TextButton", up[1].value
			i, _, j = i.IsA, (234 - _), i
		elseif _ >= 36 and _ <= 40 then
			c, _, i = "TextBox", (115 - _), up[1].value
			i, j = i.IsA, i
		elseif _ >= 41 and _ <= 50 then
			i = i(j, c)
			_ = ((i and (6)) or (142))
		elseif _ >= 51 and _ <= 52 then
			c, i = "ScrollingFrame", up[1].value
			_, i, j = (5460 / _), i.IsA, i
		elseif _ >= 53 and _ <= 64 then
			c, j = 1, up[1].value
			j.ImageTransparency = c
			_ = (((b <= c) and (8256 / _)) or (174))
		elseif _ >= 65 and _ <= 69 then
			i, e, j, a = up[1].value, 38, up[2].value, 110
			_ = ((j and (168)) or (_ + (-55)))
		elseif _ >= 70 and _ <= 75 then
			_, i = (13650 / _), i(j, c)
		elseif _ == 76 then
			e, c, a, i = 102, "Frame", 212, up[1].value
			_, i, j = 205, i.IsA, i
		elseif _ == 80 then
			c = up[1].value
			j, c = c.Name, "_text"
			i, j = (j .. c), up[2].value
			_ = ((j and (176)) or (6640 / _))
		elseif _ >= 81 and _ <= 83 then
			c = up[3].value
			c, j = nil, c[i]
			_ = (((j ~= c) and (276 - _)) or (12782 / _))
		elseif _ >= 84 and _ <= 98 then
			_, i = (_ + 15), i(j, c)
		elseif _ == 99 then
			_ = ((i and (182)) or (139 - _))
		elseif _ >= 100 and _ <= 105 then
			i = i(j, c)
			_ = (((a <= e) and (228)) or (7))
		elseif _ >= 106 and _ <= 109 then
			c = up[3].value
			c, j = nil, c[i]
			_ = (((j ~= c) and (13462 / _)) or (280 - _))
		elseif _ >= 110 and _ <= 117 then
			_, i, c = 4, up[1].value, "TextBox"
			i, j = i.IsA, i
		elseif _ == 118 then
			_, i, e, a, c = 12, up[1].value, 135, 62, "TextLabel"
			j, i = i, i.IsA
		elseif _ >= 119 and _ <= 121 then
			_, j, l = 252, up[3].value, up[1].value
			c = l.Transparency
			j[i] = c
		elseif _ >= 122 and _ <= 127 then
			j, l = up[1].value, up[3].value
			c = l[i]
			j.ImageTransparency = c
			_ = (((k >= d) and (22098 / _)) or (302 - _))
		elseif _ >= 128 and _ <= 141 then
			c, j = 1, up[1].value
			j.BackgroundTransparency = c
			_ = (((b >= c) and (118)) or (168))
		elseif _ == 142 then
			i, c = up[1].value, "ImageButton"
			_, j, i = (393 - _), i, i.IsA
		elseif _ >= 143 and _ <= 145 then
			_ = ((i and (244 - _)) or (_ + 110))
		elseif _ >= 146 and _ <= 153 then
			l, j = up[1].value, up[3].value
			c = l.ImageTransparency
			j[i] = c
			_ = (((a < e) and (_ + (-77))) or (217 - _))
		elseif _ == 154 then
			i, _, b, a, c, e = up[1].value, (_ + (-104)), 193, 153, "ImageLabel", 97
			j, i = i, i.IsA
		elseif _ >= 155 and _ <= 167 then
			return
		elseif _ == 168 then
			c = up[3].value
			c, j = nil, c[i]
			_ = (((j == c) and (35784 / _)) or (_ + (-39)))
		elseif _ >= 169 and _ <= 174 then
			i, c = up[1].value, "UIStroke"
			_, j, i = 217, i, i.IsA
		elseif _ == 175 then
			_, j, l = 165, up[1].value, up[3].value
			c = l[i]
			j.Transparency = c
		elseif _ >= 176 and _ <= 180 then
			c = up[3].value
			j, c = c[i], nil
			_ = (((j == c) and (39776 / _)) or (254))
		elseif _ == 181 then
			b = 232
			_ = ((i and (378 - _)) or (110))
		elseif _ == 182 then
			b, d, k = 167, 0, 167
			_ = ((i and (69)) or (_ + (-64)))
		elseif _ >= 183 and _ <= 190 then
			i = i(j, c)
			_ = (((a >= e) and (69)) or (145))
		elseif _ == 191 then
			c = up[1].value
			c, j = "_img", c.Name
			i, j = (j .. c), up[2].value
			_ = ((j and (239)) or (106))
		elseif _ >= 192 and _ <= 193 then
			l, _, j = up[3].value, (_ + (-39)), up[1].value
			c = l[i]
			j.TextTransparency = c
		elseif _ == 194 then
			c = up[3].value
			j, c = c[i], nil
			_ = (((j == c) and (23474 / _)) or (446 - _))
		elseif _ >= 195 and _ <= 197 then
			_ = ((i and (_ + (-117))) or (154))
		elseif _ >= 198 and _ <= 199 then
			_, i = (_ + (-18)), i(j, c)
		elseif _ == 205 then
			i = i(j, c)
			_ = ((i and (7)) or (52))
		elseif _ == 213 then
			l, j = up[1].value, up[3].value
			c = l.BackgroundTransparency
			j[i] = c
			_ = (((a <= e) and (37488 / _)) or (129))
		elseif _ >= 214 and _ <= 217 then
			i = i(j, c)
			_ = ((i and (29)) or (165))
		elseif _ >= 218 and _ <= 225 then
			c = up[3].value
			c, j = nil, c[i]
			_ = (((j ~= c) and (175)) or (_ + (-55)))
		elseif _ == 226 then
			j, l = up[3].value, up[1].value
			c = l.TextTransparency
			_, j[i] = 254, c
		elseif _ >= 227 and _ <= 228 then
			i, c = up[1].value, "TextButton"
			j, _, i = i, (43320 / _), i.IsA
		elseif _ >= 229 and _ <= 239 then
			c = up[3].value
			c, j = nil, c[i]
			_ = (((j == c) and (153)) or (64))
		elseif _ >= 240 and _ <= 251 then
			_, i = 6, i(j, c)
		elseif _ == 252 then
			_, c, j = 165, 1, up[1].value
			j.Transparency = c
		elseif _ >= 253 and _ <= 254 then
			j, c = up[1].value, 1
			j.TextTransparency = c
			_ = (((b >= c) and (154)) or (174))
		elseif _ >= 255 then
			c, _, i = "ImageButton", (339 - _), up[1].value
			j, i = i, i.IsA
		else
			break
		end
	end
	end
end

fn__e = function(up)
	return function()
	local b, c, e, _
	_ = 64
	while true do
		if _ == 1 then
			e(b, c)
			return
		elseif _ == 64 then
			_, e, c, b = 1, up[1].value, false, up[2].value
		else
			break
		end
	end
	end
end

fn_je = function(up)
	return function()
	local p, c, w, b, k, j, i, g, u, n, a, v, x, t, s, o, e, r, d, q, l
	o = 124
	while true do
		if o <= 0 then
			g = x.maxPlayers
			o = (((w > n) and (o + 62)) or (o + 16))
		elseif o == 3 then
			o = ((r and (132)) or 146)
		elseif o >= 4 and o <= 13 then
			o = ((g and (0)) or (248 / o))
		elseif o == 14 then
			b = "بننتقل عشوائياً..."
			o = (((p > e) and (2436 / o)) or (o + (-11)))
		elseif o == 16 then
			p, e = 135, 249
			o = ((r and 91) or (3))
		elseif o == 21 then
			s(b, u, d, x)
			return
		elseif o >= 22 and o <= 37 then
			o, d = 200, "بيتقل الآن..."
		elseif o >= 38 and o <= 53 then
			s, b, u = s(b)
			s, b, u = iter(s, b, u)
			d, x = s(b, u)
			u = d
			o = (((u == nil) and (210)) or (12376 / o))
		elseif o == 54 then
			o, r, s = 52, nil, math
			s, a, b = pairs, s.huge, t.data
		elseif o >= 55 and o <= 61 then
			r, o, a = x, 76, x.playing
		elseif o == 62 then
			o = ((g and (155)) or (o + 8))
		elseif o >= 63 and o <= 70 then
			o = ((g and (287 - o)) or (o + 6))
		elseif o >= 71 and o <= 89 then
			d, x = s(b, u)
			u = d
			o = (((u == nil) and (210)) or (o + 162))
		elseif o == 90 then
			b = b(u)
			s.Title = b
			d = _G
			u, d = d.SelectedLanguage, "Arabic"
			b = (u == d)
			o = ((b and (1260 / o)) or (o + 84))
		elseif o == 91 then
			r = t.data
			o = (((p <= e) and 3) or 187)
		elseif o == 106 then
			o = 125
			s(b, u)
			s, b = wait, 1
		elseif o >= 107 and o <= 118 then
			r(a)
			return
		elseif o == 124 then
			n, j, l, e, w, p, k = 18, game, 195, 151, 35, 21, 110
			i = j.PlaceId
			o, i = 246, {value = i}
			c, r = "https://games.roblox.com/v1/games/", "/servers/Public?sortOrder=Asc&limit=100"
			t = (i.value .. r)
			j = (c .. t)
			j = {value = j}
			c, t = pcall, fn_ke({j, h[1]})
		elseif o == 125 then
			o = 21
			s(b)
			u, x, s, d = i.value, up[3].value, up[5].value, r.id
			s, b = s.TeleportToPlaceInstance, s
		elseif o >= 126 and o <= 130 then
			s.Content = b
			o, b = 239, 3
			s.Duration = b
			a, r = r, r.Notify
		elseif o >= 131 and o <= 132 then
			s = t.data
			a, s = (#s), 0
			o, r = (278 - o), (a > s)
		elseif o == 146 then
			p, e = 173, 104
			o = ((r and (54)) or (157))
		elseif o >= 147 and o <= 154 then
			d = d(x)
			u.Title = d
			g = _G
			g, x = "Arabic", g.SelectedLanguage
			d = (x == g)
			o = ((d and (o + (-114))) or (351 - o))
		elseif o == 155 then
			v, o, q = x.maxPlayers, 70, x.playing
			g = (q < v)
		elseif o >= 156 and o <= 157 then
			o, r, u, b, s = (247 - o), up[2].value, "serverNotFound", up[4].value, {}
		elseif o >= 158 and o <= 163 then
			r(a)
			o, r, a = (281 - o), pcall, fn_le({h[5], i, h[3]})
		elseif o >= 164 and o <= 174 then
			p, e = 87, 54
			o = ((b and (22620 / o)) or (247))
		elseif o == 187 then
			u.Content = d
			d = 3
			u.Duration = d
			s, o, b = s.Notify, 106, s
		elseif o == 200 then
			p, e = 197, 223
			o = ((d and (187)) or (41600 / o))
		elseif o >= 201 and o <= 208 then
			d = "Teleporting now..."
			o = (((p <= e) and (187)) or (340 - o))
		elseif o >= 209 and o <= 210 then
			o = ((r and (52920 / o)) or (157))
		elseif o >= 211 and o <= 216 then
			g = x.playing
			o = (((l <= k) and (252)) or (4))
		elseif o == 217 then
			g = x.playing
			o = (((g < a) and (56)) or (16492 / o))
		elseif o >= 218 and o <= 238 then
			g = x.id
			o = ((g and (212)) or (4))
		elseif o == 239 then
			r(a, s)
			r, o, a = wait, (38957 / o), 2
		elseif o == 243 then
			r = t
			o = (((p <= e) and 16) or (91))
		elseif o == 246 then
			c, t = c(t)
			r = c
			o = ((r and 243) or (16))
		elseif o == 247 then
			b = "Teleporting randomly..."
			o = (((p < e) and (252)) or (130))
		elseif o >= 248 then
			o, d, s, x, u = 151, up[4].value, up[2].value, "serverFound", {}
		else
			break
		end
	end
	end
end

fn_pe = function(up)
	return function()
	local e, b, _
	_ = 110
	while true do
		if _ == 110 then
			_, e = 230, up[1].value
			e, b = e.Destroy, e
		elseif _ == 230 then
			e(b)
			return
		else
			break
		end
	end
	end
end

fn_wf = function(up)
	return function()
	local e, b, _, c
	_ = 119
	while true do
		if _ == 103 then
			e(b, c)
			return
		elseif _ == 119 then
			b = up[1].value
			c, _, e = true, 103, b.AutoReadyToggle
			b, e = e, e.Set
		else
			break
		end
	end
	end
end

fn_ve = function(up)
	return function()
	local d, g, _, e, c, b
	_ = 170
	while true do
		if _ <= 65 then
			b = b(c, d, g)
			_, e.BackgroundColor3 = 117, b
			e, c = up[2].value, Color3
			b, g, d, c = c.fromRGB, 255, 140, 0
		elseif _ >= 66 and _ <= 116 then
			c, e = Color3, up[1].value
			b, _, c = c.fromRGB, (5655 / _), 15
			d, g = c, 20
		elseif _ == 117 then
			b = b(c, d, g)
			_, e.Color = 177, b
		elseif _ == 170 then
			e = up[1].value
			_ = ((e and (250)) or (201))
		elseif _ >= 171 and _ <= 200 then
			return
		elseif _ == 201 then
			_ = ((e and (87)) or (177))
		elseif _ >= 202 then
			_, e = (_ + (-49)), up[2].value
		else
			break
		end
	end
	end
end

fn_de = function(up)
	return function()
	local e, l, o, i, m, g, j, k, c, a, b, d, n
	o = 42
	while true do
		if o <= 5 then
			l = l(n)
			n, a = (#l), 2
			o = (((n >= a) and (33 - o)) or (500 / o))
		elseif o >= 6 and o <= 27 then
			o, l = (75 / o), up[7].value
			l, n = l.GetWaypoints, l
		elseif o == 28 then
			a = l[2]
			n = a.Position
			up[5].value = n
			o = (((m >= g) and (40)) or (167))
		elseif o >= 29 and o <= 41 then
			o, l = 167, up[1].value
			up[5].value = l
		elseif o == 42 then
			c, g, m, l = up[1].value, 182, 66, up[2].value
			j = (c - l)
			o, n, l, i = 44, up[2].value, c, j.Unit
			c = (l - n)
			a, k, n, j, e, l = up[3].value, math, up[6].value, c.Magnitude, i, up[4].value
			d, k, b = 10, j, k.min
		elseif o == 44 then
			o, b = 253, pack(b(k, d))
		elseif o == 100 then
			n = up[1].value
			o, up[5].value = 167, n
		elseif o >= 101 and o <= 118 then
			c = up[1].value
			up[5].value = c
			return
		elseif o >= 119 and o <= 167 then
			return
		elseif o == 168 then
			a = up[7].value
			n, b = a.Status, Enum
			o, e = (32928 / o), b.PathStatus
			a = e.Success
			l = (n == a)
		elseif o >= 169 and o <= 195 then
			c = c(l)
			l = c
			o = ((l and (168)) or (o + 9))
		elseif o >= 196 and o <= 204 then
			o = ((l and (211 - o)) or (40))
		elseif o == 205 then
			l, o, c = fn_ee({h[7], h[2], h[1]}), (o + (-18)), pcall
		elseif o == 253 then
			l = l(n, a, e, unpack(b))
			c = (not l)
			o = ((c and (118)) or (205))
		else
			break
		end
	end
	end
end

fn_Ne = function(up)
	return function()
	local k, b, a, i, e, l, _, j, c
	_ = 129
	while true do
		if _ <= 1 then
			_, c = (93 / _), tick
		elseif _ >= 2 and _ <= 8 then
			_, up[8].value = 239, j
		elseif _ == 14 then
			i = i(j, c)
			_ = ((i and 121) or 195)
		elseif _ >= 28 and _ <= 37 then
			_ = ((j and (136)) or (_ + 214))
		elseif _ == 38 then
			j = up[11].value
			_ = ((j and (94)) or (_ + 33))
		elseif _ >= 39 and _ <= 72 then
			_ = ((j and (197)) or (1988 / _))
		elseif _ == 73 then
			j = nil
			j, up[11].value = true, j
			up[3].value = j
			_ = (((b > k) and (94)) or (_ + (-72)))
		elseif _ >= 74 and _ <= 83 then
			_, i = (_ + 133), up[9].value
		elseif _ == 84 then
			up[11].value, j = i, false
			up[3].value = j
			_ = (((a < e) and (84 / _)) or (195))
		elseif _ >= 85 and _ <= 93 then
			c = c()
			l = up[7].value
			j = (c + l)
			j, up[5].value = false, j
			j, up[6].value = up[2].value, j
			_ = ((j and (3534 / _)) or (239))
		elseif _ >= 94 and _ <= 105 then
			j, _, c = up[4].value, (17672 / _), up[11].value
		elseif _ == 106 then
			j, _, c = up[4].value, 154, i
		elseif _ == 121 then
			c = up[1].value
			c, j = "Bomb", c.Name
			i = (j == c)
			_ = (((a >= e) and 145) or (195))
		elseif _ == 129 then
			_, i, c, e, a = 14, up[1].value, "Tool", 130, 62
			i, j = i.IsA, i
		elseif _ >= 130 and _ <= 137 then
			_ = ((j and (144 - _)) or (32504 / _))
		elseif _ == 138 then
			_, j = (274 - _), j()
		elseif _ == 145 then
			k, b, e, a = 176, 58, 24, 10
			_ = ((j and (84)) or (73))
		elseif _ >= 146 and _ <= 187 then
			j = j(c)
			_ = (((a < e) and (38)) or (22330 / _))
		elseif _ == 188 then
			_, j = (259 - _), j(c)
		elseif _ == 195 then
			a, e = 80, 80
			_ = ((i and (82)) or (239))
		elseif _ >= 196 and _ <= 197 then
			_, j = 28, up[11].value
		elseif _ >= 198 and _ <= 215 then
			i = i()
			j = i
			_ = ((j and (_ + (-109))) or (145))
		elseif _ >= 216 and _ <= 239 then
			return
		elseif _ >= 240 then
			_, j = (380 - _), up[10].value
		else
			break
		end
	end
	end
end

fn_ne = function(up)
	return function()
	local _, i, a, g, b, c
	_ = 189
	while true do
		if _ <= 22 then
			i = nil
			i, up[2].value = nil, i
			i, up[4].value = false, i
			up[5].value, i = i, true
			_, up[3].value = 95, i
		elseif _ >= 23 and _ <= 94 then
			c = up[1].value
			c, b = "Bomb", c.Name
			i = (b == c)
			_ = (((g <= a) and (8415 / _)) or (_ + 50))
		elseif _ == 95 then
			return
		elseif _ == 143 then
			i = i(b, c)
			_ = ((i and (45)) or 187)
		elseif _ == 187 then
			_ = ((i and (22)) or 95)
		elseif _ == 189 then
			g, c, _, i, a = 69, "Tool", 143, up[1].value, 199
			b, i = i, i.IsA
		else
			break
		end
	end
	end
end

fn_ce = function(up)
	return function()
	local d, _, c, e, b
	_ = 105
	while true do
		if _ == 54 then
			e(b, c)
			return
		elseif _ == 105 then
			e, d = up[1].value, Enum
			d, _, c = up[2].value, 54, d.KeyCode
			b, c, e = e, c[d], e.SetToggleKey
		else
			break
		end
	end
	end
end

fn_ae = function(up)
	return function(i)
	local j, a, c, e, g, k, l, _
	_ = 255
	while true do
		if _ <= 120 then
			_, l, a = 121, up[1].value, math
			e, a, g = l, 1, a.random
			e = (#e)
		elseif _ == 121 then
			g = g(a, e)
			c = l[g]
			j = (j .. c)
			_ = (((k >= a) and (18271 / _)) or (170 - _))
		elseif _ == 143 then
			l, _, c, a, g = j, 206, j.sub, i, 1
		elseif _ == 151 then
			k, c = 208, (#j)
			_ = (((c < i) and (49)) or 143)
		elseif _ == 206 then
			c = pack(c(l, g, a))
			return unpack(c)
		elseif _ == 255 then
			_, j = 151, ""
		else
			break
		end
	end
	end
end

fn_if_ = function(up)
	return function()
	local c, a, e, _, g, d, i, b, j
	_ = 219
	while true do
		if _ == 11 then
			a = a(e)
			_, g.Title = 239, a
			e, a = "skinChangeSuccess", up[3].value
		elseif _ >= 12 and _ <= 58 then
			a, g, c, _, e = up[3].value, {}, up[4].value, 128, "notification"
		elseif _ == 59 then
			a = a(e)
			g.Content = a
			_, a = 141, 3
			g.Duration = a
			c, d = c.Notify, c
		elseif _ == 68 then
			_ = ((j and 157) or (56))
		elseif _ == 76 then
			_, c = 203, 1
			i, c = (i + c), up[1].value
		elseif _ >= 77 and _ <= 127 then
			_, c = (295 - _), (not j)
		elseif _ == 128 then
			a = a(e)
			_, g.Title = 59, a
			e, a = "skinChangeFail", up[3].value
		elseif _ == 129 then
			return
		elseif _ >= 130 and _ <= 141 then
			c(d, g)
			_ = (((b < a) and (76)) or (_ + (-12)))
		elseif _ == 145 then
			_ = 129
			c(d, g)
		elseif _ == 157 then
			c, e, _, a, g = up[4].value, "notification", 11, up[3].value, {}
		elseif _ == 171 then
			b = 158
			_ = ((c and 76) or 68)
		elseif _ == 179 then
			d = d(g, a)
			_, j = 251, d
		elseif _ == 203 then
			_, c = 179, c()
			d, a, g = up[2].value, true, c
		elseif _ == 219 then
			_, j, i = 251, false, 0
		elseif _ == 239 then
			a = a(e)
			g.Content = a
			a = 3
			_, g.Duration = 145, a
			d, c = c, c.Notify
		elseif _ == 251 then
			d = 15
			c = (i < d)
			_ = ((c and (124)) or 171)
		else
			break
		end
	end
	end
end

fn_Be = function(up)
	return function()
	local A, q, y, j, u, f, p, k, d, w, s, m, x, g, _, l, b, r, a, n, o, B, c, i, t, e
	o = 189
	while true do
		if o <= 1 then
			x, o, g = findPlayerInArenas, (207 / o), d
		elseif o >= 2 and o <= 6 then
			b, f = 183, 87
			o = ((p and (232 / o)) or (125 - o))
		elseif o >= 7 and o <= 9 then
			x = "الكل"
			o = (((m < a) and (231)) or (175 - o))
		elseif o == 10 then
			s()
			return
		elseif o >= 11 and o <= 20 then
			s = {}
			s, y = j, s
			o = ((s and (147)) or (138 - o))
		elseif o == 21 then
			m, a = 141, 84
			o = ((d and (150)) or (52))
		elseif o >= 22 and o <= 23 then
			m, a, q, g = 230, 211, 4, 1
			B = g
			o = (((q ~= q) and (1081 / o)) or (111 - o))
		elseif o >= 24 and o <= 27 then
			o = (((B <= 0) and (2472 / o)) or (o + 69))
		elseif o >= 28 and o <= 31 then
			o, i = (1148 / o), up[2].value
		elseif o == 32 then
			o, B, g = 73, x, j.Slots
			q, g = g, g.FindFirstChild
		elseif o >= 33 and o <= 38 then
			o, p = 226, j.Slots
			e, _, l = tostring, p[x], g
		elseif o == 39 then
			d = d(x)
			x = d
			o = ((x and (1911 / o)) or (219))
		elseif o >= 40 and o <= 42 then
			i = i()
			o = ((i and (251)) or (3157 / o))
		elseif o == 43 then
			o, x, d = (1677 / o), up[6].value, findTargetPlayer
		elseif o >= 44 and o <= 45 then
			o = ((e and (104)) or (o + 11))
		elseif o >= 46 and o <= 47 then
			d, x = s(A, u)
			u = d
			o = (((u == nil) and (11985 / o)) or (o + (-15)))
		elseif o == 48 then
			s, A, u = s(A)
			s, A, u = iter(s, A, u)
			d, x = s(A, u)
			u = d
			o = (((u == nil) and (o + 207)) or (32))
		elseif o >= 49 and o <= 51 then
			o, x = 219, d.Parent
		elseif o == 52 then
			o = ((d and (188)) or (71))
		elseif o >= 53 and o <= 57 then
			g = (g + B)
			o = (((B > 0) and (o + 136)) or (24))
		elseif o >= 58 and o <= 68 then
			l, p = "Player", _.Data
			o, p, e = 215, p.FindFirstChild, p
		elseif o == 69 then
			o = ((p and (15939 / o)) or (56))
		elseif o >= 70 and o <= 71 then
			return
		elseif o >= 72 and o <= 73 then
			g = g(q, B)
			o = ((g and (96 - o)) or (47))
		elseif o >= 74 and o <= 76 then
			o = (((d == x) and (83)) or (118 - o))
		elseif o == 77 then
			o, i = (252 - o), isInGame
		elseif o >= 78 and o <= 82 then
			b, f = 124, 136
			o = ((e and (o + 70)) or (o + (-33)))
		elseif o >= 83 and o <= 87 then
			d, o, x = findPlayerInArenas, (266 - o), nil
		elseif o == 88 then
			o = (((B > 0) and (11616 / o)) or (146))
		elseif o >= 89 and o <= 94 then
			o = (((B ~= B) and (4371 / o)) or (o + (-55)))
		elseif o == 95 then
			return
		elseif o >= 96 and o <= 97 then
			o = 56
			e(l, k)
		elseif o == 98 then
			e = p.Parent
			o = (((f >= b) and (145)) or (78))
		elseif o >= 99 and o <= 100 then
			o, d = 21, s
		elseif o >= 101 and o <= 102 then
			o, s, A, y, u = (o + 51), j, c, up[8].value, t
		elseif o == 103 then
			o = (((g < q) and (47)) or (93))
		elseif o == 104 then
			l = table
			l, o, k, e = y, 97, p, l.insert
		elseif o >= 105 and o <= 112 then
			o, p = 4, p(e, l)
		elseif o == 113 then
			_ = _(p, unpack(e))
			p = _
			o = ((p and (250)) or (4))
		elseif o >= 114 and o <= 118 then
			m, a = 254, 251
			o = ((g and (o + 50)) or (8236 / o))
		elseif o == 119 then
			o = ((s and (18564 / o)) or (30345 / o))
		elseif o >= 120 and o <= 125 then
			o = ((p and (165)) or (69))
		elseif o == 126 then
			i, j, c, t, r = i()
			o = ((i and (19026 / o)) or (185))
		elseif o >= 127 and o <= 132 then
			o = (((g > q) and (o + (-85))) or (146))
		elseif o >= 133 and o <= 144 then
			o = (((g < q) and (47)) or (38))
		elseif o == 145 then
			d = y
			o = ((d and (245 - o)) or (o + (-124)))
		elseif o == 146 then
			o = (((B ~= B) and (282 - o)) or (352 - o))
		elseif o == 147 then
			o, s, u, A = (24843 / o), j.FindFirstChild, "Slots", j
		elseif o >= 148 and o <= 149 then
			k, o, l, n, w = j, (o + 19), up[5].value, g, x
		elseif o == 150 then
			d = A
			o = (((m < a) and (171 - o)) or (o + (-98)))
		elseif o == 151 then
			a, y, m = 110, (not r), 85
			o = ((y and (15251 / o)) or (19))
		elseif o >= 152 and o <= 155 then
			y(s, A, u)
			return
		elseif o == 156 then
			o, x, g, s, d = 48, "Left", "Right", pairs, {}
			d[1], d[2] = x, g
			A = d
		elseif o >= 157 and o <= 163 then
			o, x = (o + (-88)), "Everyone"
		elseif o >= 164 and o <= 165 then
			o, l = (11385 / o), _.Data
			e = l.Player
			p = e.Value
		elseif o == 166 then
			o, B, q, g, _ = (37350 / o), d, y, up[8].value, x
		elseif o == 167 then
			l = l(k, w, n)
			e = (not l)
			o = (((f < b) and (165)) or (45))
		elseif o == 168 then
			a, m = 135, 89
			o = ((x and (75)) or (o + (-5)))
		elseif o >= 169 and o <= 170 then
			s = s(A, u)
			o = (((m >= a) and (75)) or (119))
		elseif o == 171 then
			m, a, o, i = 149, 123, 126, up[4].value
		elseif o >= 172 and o <= 175 then
			i = i()
			o = ((i and (39725 / o)) or (171))
		elseif o >= 176 and o <= 183 then
			d, x, g, q = d(x)
			s, u, A, o, y = x, q, g, (26535 / o), d
		elseif o >= 184 and o <= 187 then
			d, q, s, y, u, A = up[6].value, _G, nil, nil, nil, nil
			q, g = "Arabic", q.SelectedLanguage
			x = (g == q)
			o = ((x and (1295 / o)) or (168))
		elseif o == 188 then
			g, o, d, q, B, x = s, 246, findBestSlot, A, u, y
		elseif o == 189 then
			j = up[1].value
			i = (not j)
			o = ((i and (252)) or (28))
		elseif o >= 190 and o <= 192 then
			o = (((g > q) and (47)) or (24))
		elseif o >= 193 and o <= 206 then
			o = (((B <= 0) and (136)) or (38))
		elseif o == 207 then
			x, g, q, B = x(g)
			y, s, u, A = x, g, B, q
			o = (((m >= a) and (o + 44)) or (o + (-62)))
		elseif o >= 208 and o <= 218 then
			p = p(e, l)
			o = (((m > a) and (121)) or (147))
		elseif o == 219 then
			o = ((x and (1)) or (145))
		elseif o >= 220 and o <= 224 then
			o, g = 116, x
		elseif o == 225 then
			g(q, B, _)
			o = (((m >= a) and (71)) or (o + (-60)))
		elseif o == 226 then
			o, e = 113, pack(e(l))
			_, p = _.FindFirstChild, _
		elseif o == 227 then
			return
		elseif o >= 228 and o <= 229 then
			o, s = 10, up[7].value
		elseif o >= 230 and o <= 231 then
			l = _.Data
			e = l.Player
			p, l = e.Value, up[3].value
			e = (p ~= l)
			o = ((e and (98)) or (o + (-153)))
		elseif o >= 232 and o <= 246 then
			d, x = d(x, g, q, B)
			g = d
			o = ((g and (221)) or (116))
		elseif o >= 247 and o <= 250 then
			o, e, p, l = 112, _, _.FindFirstChild, "Data"
		elseif o == 251 then
			return
		elseif o == 252 then
			return
		elseif o >= 253 then
			A, s = 0, (#y)
			o = (((s == A) and (229)) or (95))
		else
			break
		end
	end
	end
end

fn_Le = function(up)
	return function()
	local s, l, u, t, j, d, _, g, c, r, e, q, n, o, a, b, i, m
	o = 143
	while true do
		if o <= 12 then
			o, t, r, a = (262 - o), up[3].value, j.value, i
		elseif o >= 13 and o <= 39 then
			u = u(d, m)
			o, g = (221 - o), CFrame
			n, g, m = math, 0, g.Angles
			n, q = u, n.rad
		elseif o >= 40 and o <= 62 then
			e = 160
			o = ((a and (8440 / o)) or (o + 35))
		elseif o == 63 then
			return
		elseif o >= 64 and o <= 80 then
			return
		elseif o >= 81 and o <= 87 then
			d(m, g)
			m = task
			o, m, d, g = (299 - o), 0.015, m.delay, fn_Me({j, b})
		elseif o == 88 then
			t = c
			o = (((e > l) and (97)) or (1056 / o))
		elseif o >= 89 and o <= 97 then
			o = ((t and (12)) or (7275 / o))
		elseif o >= 98 and o <= 110 then
			j = up[2].value
			i = j.Character
			j = (not i)
			o = ((j and (205)) or (226 - o))
		elseif o >= 111 and o <= 116 then
			c, o, j, t = i, (266 - o), i.FindFirstChild, "HumanoidRootPart"
		elseif o >= 117 and o <= 142 then
			o, a = 40, r
		elseif o == 143 then
			j, e, l = up[1].value, 115, 86
			i = (not j)
			o = ((i and (63)) or (110))
		elseif o == 150 then
			j = j(c, t)
			j = {value = j}
			o, j[2] = 255, j
			c, r, t = i.FindFirstChildOfClass, "Humanoid", i
		elseif o >= 151 and o <= 188 then
			m = m(g, q, n)
			d = (b.value * m)
			j.value.CFrame = d
			o, m = (402 - o), Vector3
			d, n = m.new, j.value.AssemblyLinearVelocity
			q, n = n.X, 0.4
			q, g = s.X, (q * n)
			_, g, m = j.value.AssemblyLinearVelocity, a, (g + q)
			n, _ = _.Z, 0.4
			q, n = (n * _), s.Z
			q = (q + n)
		elseif o >= 189 and o <= 203 then
			b = b(u, d)
			u, a = j.value.CFrame, (s + b)
			g, d, b = math, 10, u.LookVector
			g, q, o, m = 0, 4, 226, g.random
		elseif o == 204 then
			q = q(n)
			o, n = 183, 0
		elseif o >= 205 and o <= 210 then
			return
		elseif o >= 211 and o <= 217 then
			o, u, s = (o + (-22)), math, 54
			b, u, d = u.random, (-2), 3
		elseif o == 218 then
			d(m, g)
			o = (((e <= m) and (o + (-7))) or (16350 / o))
		elseif o >= 219 and o <= 225 then
			d = d(m, g, q)
			o, j.value.AssemblyLinearVelocity = 81, d
			q = Enum
			g = q.HumanoidStateType
			g, m, d = g.Jumping, c, c.ChangeState
		elseif o == 226 then
			m = m(g, q)
			u = (d + m)
			s, b = (b * u), j.value.CFrame
			b = {value = b}
			o, d = 17, math
			u, d, m = d.random, 40, 60
		elseif o >= 227 and o <= 250 then
			t, r = t(r, a)
			a = t
			o = ((a and (131)) or (40))
		elseif o >= 251 then
			c = c(t, r)
			t = j.value
			o = ((t and (o + (-167))) or (o + (-158)))
		else
			break
		end
	end
	end
end

fn_qe = function()
	return function()
	local b, c, e, _
	_ = 147
	while true do
		if _ == 146 then
			_, e = 167, e(b, c)
			e = {value = e}
			b, c = pcall, fn_se({e})
		elseif _ == 147 then
			_, e, c = 146, game, "VirtualUser"
			b, e = e, e.GetService
		elseif _ == 167 then
			b(c)
			_, c = 215, fn_re({e})
		elseif _ == 215 then
			b(c)
			return
		else
			break
		end
	end
	end
end

fn_Se = function()
	return function(e)
	local b, c, _
	_ = 120
	while true do
		if _ == 81 then
			b(c)
			return
		elseif _ == 120 then
			e = {value = e}
			_, e[2] = 81, e
			b, c = spawn, fn_Ue({e})
		else
			break
		end
	end
	end
end

fn_Re = function()
	return function(e)
	local c, _, b
	_ = 85
	while true do
		if _ == 53 then
			b(c)
			return
		elseif _ == 85 then
			_, e = 53, {value = e}
			b, c = spawn, fn_Te({e})
		else
			break
		end
	end
	end
end

fn_Ge = function(up)
	return function(i)
	local c, p, g, r, _, q, s, m, j, d, l, a, o, b, k
	o = 164
	while true do
		if o <= 56 then
			o = ((j and (4512 / o)) or (135))
		elseif o == 57 then
			a = a(s, b)
			r, s = a.Position, CFrame
			b, a = r.X, s.new
			s, k = (-b), r.Y
			b, o, d = (-k), (308 - o), r.Z
			d, k = 1, (-d)
			k = (k + d)
		elseif o >= 58 and o <= 76 then
			g = g(q)
			d = (m * g)
			k.CFrame = d
			return
		elseif o >= 77 and o <= 95 then
			o, d = 202, pack(d(m, g, q))
		elseif o == 96 then
			return
		elseif o >= 97 and o <= 134 then
			g = g(q)
			o, q = 64, (l - a)
			m, q = (g * q), CFrame
			g, q = q.new, b
		elseif o == 135 then
			l = up[4].value
			c, r = l.MoveDirection, up[3].value
			l = (r * i)
			l, j = up[2].value, (c * l)
			c, a = l.CFrame, workspace
			r = a.CurrentCamera
			l = r.CFrame
			b, o, s, a = l, (7695 / o), c, c.ToObjectSpace
		elseif o == 164 then
			_, c, p = 117, up[1].value, 30
			j = (not c)
			o = ((j and (47)) or (232))
		elseif o == 191 then
			b = b(k, d)
			k, q = up[2].value, CFrame
			g, o, q = q.new, (24639 / o), s
		elseif o >= 192 and o <= 202 then
			o, b = 191, b(k, unpack(d))
			k, d, b = b, j, b.VectorToObjectSpace
		elseif o >= 203 and o <= 232 then
			c = up[2].value
			j = (not c)
			o = (((_ >= p) and (279 - o)) or (232))
		elseif o >= 233 then
			a = a(s, b, k)
			l = (l * a)
			a, s, k = l.Position, c.Position, CFrame
			k, m, o, b = a, Vector3, (328 - o), k.new
			d, q, m, g = m.new, s.Z, s.X, a.Y
		else
			break
		end
	end
	end
end

fn_we = function(up)
	return function()
	local b, e, c, _
	_ = 32
	while true do
		if _ == 32 then
			_, c, e = 85, up[2].value, up[1].value
			b, e = e, e.GetUserIdFromNameAsync
		elseif _ == 85 then
			e = pack(e(b, c))
			return unpack(e)
		else
			break
		end
	end
	end
end

fn_mf = function(up)
	return function()
	local c, b, _, e
	_ = 166
	while true do
		if _ == 14 then
			e(b, c)
			return
		elseif _ == 166 then
			e, _, b, c = up[1].value, 14, up[2].value, up[3].value
		else
			break
		end
	end
	end
end

fn_lf = function(up)
	return function()
	local b, c, e, _
	_ = 159
	while true do
		if _ == 159 then
			e, c = up[1].value, up[2].value
			e, _, b = e.CreateHumanoidModelFromUserId, 227, e
		elseif _ == 227 then
			e = pack(e(b, c))
			return unpack(e)
		else
			break
		end
	end
	end
end

fn_Ce = function(up)
	return function()
	local e, c, b, _
	_ = 148
	while true do
		if _ == 57 then
			e(b, c)
			_, b = 226, task
			b, e = 0.1, b.wait
		elseif _ == 148 then
			e, c = up[1].value, "Humanoid"
			_, e, b = 57, e.WaitForChild, e
		elseif _ == 156 then
			e(b, c)
			return
		elseif _ == 226 then
			e(b)
			b, c, _, e = up[3].value, true, 156, up[2].value
		else
			break
		end
	end
	end
end

fn_sf = function(up)
	return function()
	local c, b, _, d, e
	_ = 152
	while true do
		if _ == 20 then
			_, c = 175, pack(c(d))
			b, e = e, e.Set
		elseif _ == 152 then
			b, c = up[1].value, up[2].value
			d, _, c, e = up[3].value, 20, tostring, b[c]
		elseif _ == 175 then
			e(b, unpack(c))
			return
		else
			break
		end
	end
	end
end

fn_rf = function(up)
	return function()
	local k, e, j, g, o, q, l, a, b, d, c, i, p, m
	o = 33
	while true do
		if o == 33 then
			o, j = 144, {}
			c, i, j = up[1].value, j, ipairs
		elseif o == 89 then
			return i
		elseif o == 91 then
			p, a = j(c, l)
			l = p
			o = (((l == nil) and (89)) or 111)
		elseif o == 111 then
			b, m = a.min, math
			o, d = 116, m.random
		elseif o == 116 then
			o, d = 178, d()
			q, g = a.min, a.max
			m = (g - q)
			k = (d * m)
			e, k, d = (b + k), 10, a.decimals
			g, k, b = math, a.flag, (k ^ d)
			g, q, m = (e * b), 0.5, g.floor
			g = (g + q)
		elseif o == 144 then
			j, c, l = j(c)
			j, c, l = iter(j, c, l)
			p, a = j(c, l)
			l = p
			o = (((l == nil) and (89)) or 111)
		elseif o == 178 then
			o, m = 91, m(g)
			d = (m / b)
			i[k] = d
		else
			break
		end
	end
	end
end

fn_fe = function(up)
	return function()
	local c, e, l, g, b, i, j, a, k, d, p, o, _
	o = 60
	while true do
		if o <= 49 then
			o, c = (o + 196), pack(c(l, p, a))
		elseif o >= 50 and o <= 59 then
			l = Vector3
			l, c, p, o, a = i.X, l.new, 0, (12064 / o), i.Z
		elseif o == 60 then
			_, g, j = 194, 129, up[1].value
			i = (not j)
			o = ((i and (93)) or (112))
		elseif o >= 61 and o <= 87 then
			c = 1.1
			j = (j * c)
			o = (((g <= c) and (178)) or (o + (-29)))
		elseif o >= 88 and o <= 99 then
			g, _ = 158, 140
			o = ((i and (21948 / o)) or (245 - o))
		elseif o == 100 then
			p = c.Unit
			p, l, e = up[2].value, (p * j), Vector3
			d, e, a = p, l.X, e.new
			k = d.Velocity
			o, k, b = 216, l.Z, k.Y
		elseif o >= 101 and o <= 135 then
			j = up[2].value
			i = (not j)
			o = (((g < _) and (93)) or (300 - o))
		elseif o >= 136 and o <= 151 then
			return
		elseif o == 152 then
			c = up[2].value
			j = c.Parent
			i = (not j)
			o = (((g < _) and (347 - o)) or (236))
		elseif o >= 153 and o <= 177 then
			j, g = up[4].value, 51
			i = j.MoveDirection
			j, c = i.Magnitude, 0.01
			o = (((j > c) and (195)) or (188))
		elseif o >= 178 and o <= 187 then
			l, c, g = 5, up[3].value, 116
			o = (((c >= l) and (o + (-91))) or (58))
		elseif o == 188 then
			c = up[2].value
			j, p = c.Velocity, Vector3
			l, a, o, e = p.new, j.X, 190, 0.8
			e, p, a, b = j.Z, (a * e), j.Y, 0.8
			e = (e * b)
		elseif o >= 189 and o <= 190 then
			l = l(p, a, e)
			c.Velocity = l
			o = (((g < b) and (178)) or (136))
		elseif o >= 191 and o <= 195 then
			j, l = up[5].value, math
			o, p, c, a, l = 49, 1, l.clamp, 10, up[3].value
		elseif o >= 196 and o <= 215 then
			c = c(l, p, a)
			l, p = c.Magnitude, 0
			o = (((l > p) and (20800 / o)) or (28288 / o))
		elseif o == 216 then
			o, a = (29376 / o), a(e, b, k)
			p.Velocity = a
		elseif o >= 217 and o <= 235 then
			return
		elseif o >= 236 and o <= 244 then
			_ = 117
			o = ((i and (o + (-19))) or (391 - o))
		elseif o == 245 then
			j = j(unpack(c))
			c, l = up[3].value, 7
			o = (((c >= l) and (246)) or (178))
		elseif o >= 246 then
			c = 1.2
			j = (j * c)
			o = (((_ > c) and (58)) or (22878 / o))
		else
			break
		end
	end
	end
end

fn_Yd = function(up)
	return function()
	local k, l, _, j, i, g, b, c, a
	_ = 126
	while true do
		if _ <= 8 then
			j = up[4].value
			i = j.MoveDirection
			j, c = i.Magnitude, 0.01
			_ = (((j > c) and (190)) or (156 / _))
		elseif _ == 9 then
			return
		elseif _ >= 10 and _ <= 47 then
			j = j(unpack(c))
			c = up[2].value
			a = c
			a, g = (i * j), a.CFrame
			l = (g + a)
			c.CFrame = l
			_ = (((b >= k) and (85)) or (7020 / _))
		elseif _ >= 48 and _ <= 84 then
			b, k = 0, 156
			_ = ((i and (133 - _)) or (4320 / _))
		elseif _ == 85 then
			_ = ((i and (94 - _)) or (86 - _))
		elseif _ >= 86 and _ <= 90 then
			_, c = (_ + (-5)), up[2].value
			j = c.Parent
			i = (not j)
		elseif _ >= 91 and _ <= 123 then
			_, c = (5535 / _), pack(c(l, g, a))
		elseif _ == 126 then
			j = up[1].value
			i = (not j)
			_ = ((i and (48)) or (223))
		elseif _ >= 156 and _ <= 189 then
			return
		elseif _ == 190 then
			j, l = up[5].value, math
			a, _, l, g, c = 10, 123, up[3].value, 1, l.clamp
		elseif _ >= 191 then
			j = up[2].value
			_, i = (_ + (-175)), (not j)
		else
			break
		end
	end
	end
end

fn_jf = function(up)
	return function(e)
	local d, c, _, b
	_ = 158
	while true do
		if _ == 43 then
			b = b(c, d)
			_ = ((b and 121) or (202))
		elseif _ == 56 then
			return
		elseif _ == 121 then
			c, d = e.Name, "Bomb"
			_, b = 202, (c == d)
		elseif _ == 154 then
			_, d = 56, d()
			b[c] = d
		elseif _ == 158 then
			c, _, d, b = e, 43, "Tool", e.IsA
		elseif _ == 202 then
			_ = ((b and 238) or (56))
		elseif _ == 238 then
			b, d, _, c = up[1].value, tick, 154, up[2].value
		else
			break
		end
	end
	end
end

fn_kf = function(up)
	return function(i)
	local j, a, e, _, c, d
	_ = 95
	while true do
		if _ == 95 then
			d, _, c, a, j, e = "Tool", 197, i, 219, i.IsA, 151
		elseif _ >= 96 and _ <= 97 then
			_, j, c, d = 136, up[1].value, up[2].value, tick
		elseif _ >= 98 and _ <= 135 then
			a, e = 217, 17
			_ = ((j and (97)) or (15150 / _))
		elseif _ == 136 then
			d = d()
			j[c] = d
			_ = (((a <= e) and (101)) or (20400 / _))
		elseif _ >= 137 and _ <= 150 then
			return
		elseif _ >= 151 and _ <= 162 then
			c, d = i.Name, "Bomb"
			j = (c == d)
			_ = (((a > e) and (263 - _)) or (26244 / _))
		elseif _ == 197 then
			j = j(c, d)
			_ = ((j and (162)) or (101))
		else
			break
		end
	end
	end
end

fn_df = function(up)
	return function()
	local e, b, c, d, _, g
	_ = 150
	while true do
		if _ <= 139 then
			e(b)
			_ = (((d >= g) and (466 / _)) or (150))
		elseif _ == 140 then
			e = e(b, c)
			up[1].value = e
			return
		elseif _ == 150 then
			g, d, e = 36, 219, up[1].value
			_ = ((e and (255)) or (233))
		elseif _ >= 151 and _ <= 233 then
			b = up[2].value
			c, e = fn_ef({h[4], h[3]}), b.JumpRequest
			_, b, e = (_ + (-93)), e, e.Connect
		elseif _ >= 234 then
			_, e = 2, up[1].value
			e, b = e.Disconnect, e
		else
			break
		end
	end
	end
end

fn_bf = function(up)
	return function()
	local c, d, e, b, _
	_ = 163
	while true do
		if _ <= 58 then
			_, e = (277 - _), up[1].value
			e, b = e.Disconnect, e
		elseif _ == 59 then
			return
		elseif _ == 163 then
			c, d, e = 155, 96, up[1].value
			_ = ((e and (32)) or (59))
		elseif _ >= 164 then
			e(b)
			e = nil
			up[1].value = e
			_ = (((c <= d) and (163)) or (304 - _))
		else
			break
		end
	end
	end
end

fn_cf = function(up)
	return function()
	local b, e, _
	_ = 173
	while true do
		if _ == 77 then
			return
		elseif _ == 98 then
			_, e = 213, up[2].value
		elseif _ == 173 then
			b = task
			_, b, e = 204, 0.5, b.wait
		elseif _ == 204 then
			e(b)
			e = up[1].value
			_ = ((e and 98) or 77)
		elseif _ == 213 then
			_ = 77
			e()
		else
			break
		end
	end
	end
end

fn_me = function(up)
	return function()
	local _, e, b
	_ = 174
	while true do
		if _ == 174 then
			e, _, b = up[1].value, 223, up[2].value
		elseif _ == 223 then
			e(b)
			return
		else
			break
		end
	end
	end
end

fn_oe = function(up)
	return function()
	local r, t, c, y, d, p, l, x, j, s, m, b, _, e, k, q, i, n, u, g, v, o
	o = 185
	while true do
		if o <= 6 then
			x = x()
			g = 0.5
			d, x = (x - g), 1.6
			u, q, o, d = (d * x), math, (150 / o), 0
			g = q.random
		elseif o == 7 then
			o, x = (o + 125), x(g, q, v)
			d = x
		elseif o >= 8 and o <= 15 then
			b = nil
			up[3].value = b
			return
		elseif o >= 16 and o <= 22 then
			o = ((r and (83)) or (76))
		elseif o >= 23 and o <= 25 then
			return
		elseif o >= 26 and o <= 27 then
			u = Vector3
			b, o, g = u.new, 2, math
			x = g.random
		elseif o >= 28 and o <= 30 then
			s = up[3].value
			y = s.Character
			r = y.HumanoidRootPart
			b, s = j.Position, r.Position
			y = (s - b)
			s, b = y.Magnitude, 50
			o = (((s > b) and (45 - o)) or (57 - o))
		elseif o >= 31 and o <= 41 then
			u = u(d, x)
			j.CFrame = u
			u = 1.5
			o = (((s > u) and (184)) or (154))
		elseif o >= 42 and o <= 46 then
			o = ((r and (235)) or (202 - o))
		elseif o >= 47 and o <= 48 then
			d = d(x, g, q)
			g, x = 0, d.Magnitude
			o = (((x == g) and (85)) or (132))
		elseif o >= 49 and o <= 63 then
			y = y(s)
			r = (not y)
			o = (((n >= m) and (o + 67)) or (4293 / o))
		elseif o == 64 then
			o, x, g, d = (135 - o), c, u, c.MoveTo
		elseif o >= 65 and o <= 69 then
			o, s = 22, up[3].value
			y = s.Character
			r = (not y)
		elseif o == 70 then
			b = b(u, d, x)
			o, d = (o + (-29)), CFrame
			x, d, u = r.Position, j.Position, d.new
			x = (x + b)
		elseif o == 71 then
			o = (17963 / o)
			d(x, g)
		elseif o == 72 then
			j = j()
			o = ((j and (172 - o)) or (12024 / o))
		elseif o >= 73 and o <= 75 then
			o, g = 70, g()
			q = 0.5
			g, x = 1.6, (g - q)
			x = (x * g)
		elseif o == 76 then
			s = up[3].value
			y, o, b = s.Character, 104, "HumanoidRootPart"
			y, s = y.FindFirstChild, y
		elseif o >= 77 and o <= 80 then
			o, v = (9954 / o), v(_, p)
		elseif o == 81 then
			o = ((r and (o + (-59))) or (69))
		elseif o >= 82 and o <= 83 then
			n, m = 214, 254
			o = ((r and (19754 / o)) or (113 - o))
		elseif o == 84 then
			m, o, n, j = 115, 243, 193, up[9].value
		elseif o == 85 then
			o, g = (92 - o), Vector3
			x, q, g = g.new, 0, 1
			v = q
		elseif o == 86 then
			o = ((j and (2150 / o)) or (o + 49))
		elseif o >= 87 and o <= 88 then
			r = r()
			y, o, s = up[6].value, (271 - o), r
		elseif o >= 89 and o <= 90 then
			n, p, k, m = 78, j.Position, q.Character, 174
			l = k.HumanoidRootPart
			e = l.Position
			_ = (p - e)
			v = _.Magnitude
			o = (((v < b) and (119)) or (142))
		elseif o >= 91 and o <= 95 then
			t = t()
			s = up[5].value
			s, y = 0.15, (t - s)
			r = (y >= s)
			o = ((r and (46)) or (148))
		elseif o >= 96 and o <= 103 then
			j = nil
			up[3].value = j
			return
		elseif o == 104 then
			o, y = (o + (-21)), y(s, b)
			r = (not y)
		elseif o >= 105 and o <= 116 then
			o, j = (8352 / o), up[8].value
		elseif o >= 117 and o <= 119 then
			b, s = v, q
			o = (((n < m) and (o + 23)) or (10115 / o))
		elseif o == 120 then
			o, up[3].value = 156, s
		elseif o == 121 then
			o = ((v and (o + 12)) or (126))
		elseif o == 122 then
			u, d, x = u(d)
			u, d, x = iter(u, d, x)
			g, q = u(d, x)
			x = g
			o = (((x == nil) and (242 - o)) or (196))
		elseif o >= 123 and o <= 126 then
			o = ((v and (o + (-36))) or (17892 / o))
		elseif o >= 127 and o <= 132 then
			d, v = d.Unit, math
			o, q, v = 240, v.sin, tick
		elseif o == 133 then
			o, p, v = 79, "HumanoidRootPart", q.Character
			v, _ = v.FindFirstChild, v
		elseif o >= 134 and o <= 135 then
			o, t, r, c = (33615 / o), i, "Humanoid", i.FindFirstChild
		elseif o >= 136 and o <= 139 then
			r, t, o, c = "HumanoidRootPart", i, 189, i.FindFirstChild
		elseif o >= 140 and o <= 142 then
			g, q = u(d, x)
			x = g
			o = (((x == nil) and (120)) or (196))
		elseif o >= 143 and o <= 147 then
			return
		elseif o == 148 then
			y = up[3].value
			o, r = (6808 / o), (not y)
		elseif o >= 149 and o <= 155 then
			d, x, o, u = c, r.Position, (399 - o), c.MoveTo
		elseif o == 156 then
			n, m, y = 128, 236, up[3].value
			r = (not y)
			o = ((r and (81)) or (337 - o))
		elseif o >= 157 and o <= 158 then
			v = v(_)
			o = ((v and (34918 / o)) or (o + (-37)))
		elseif o >= 159 and o <= 163 then
			j = up[4].value
			i = j.Character
			j = (not i)
			o = ((j and (86)) or (302 - o))
		elseif o >= 164 and o <= 165 then
			return
		elseif o >= 166 and o <= 167 then
			c, o, t, j = i.Humanoid, 95, tick, i.HumanoidRootPart
		elseif o >= 168 and o <= 177 then
			q = q(v)
			o, v = 64, 1.4
			g = (q * v)
			x = (d * g)
			u = (u + x)
		elseif o >= 178 and o <= 181 then
			s, o, y = up[3].value, (o + (-128)), up[2].value
		elseif o >= 182 and o <= 183 then
			y = y(s)
			s, u = nil, math
			b, d, o, u = u.huge, y, (o + (-61)), pairs
		elseif o == 184 then
			g, q, d = y.Unit, 0.8, r.Position
			x = (g * q)
			u, d = (d - x), 5
			o = (((s <= d) and (216)) or (248 - o))
		elseif o == 185 then
			j = up[1].value
			i = (not j)
			o = ((i and (144)) or (84))
		elseif o >= 186 and o <= 189 then
			c = c(t, r)
			j = (not c)
			o = (((n > m) and (86)) or (o + (-47)))
		elseif o >= 190 and o <= 196 then
			_, o, v = q, (o + (-38)), up[2].value
		elseif o == 197 then
			return
		elseif o >= 198 and o <= 220 then
			x = Vector3
			o, d, g = (o + (-168)), x.new, y.Z
			g, x, q = 0, (-g), y.X
		elseif o == 221 then
			o, v = 121, q.Character
		elseif o >= 222 and o <= 237 then
			o, up[5].value, r = 88, t, up[7].value
		elseif o == 238 then
			r = nil
			up[3].value = r
			return
		elseif o >= 239 and o <= 242 then
			v = v()
			o, _ = 177, 8
			v = (v * _)
		elseif o >= 243 and o <= 244 then
			j = j()
			i = (not j)
			o = ((i and (165)) or (39609 / o))
		elseif o == 245 then
			u(d, x)
			o = (((n >= m) and (163)) or (253))
		elseif o >= 246 and o <= 249 then
			c = c(t, r)
			j = (not c)
			o = ((j and (197)) or (116))
		elseif o >= 250 then
			return
		else
			break
		end
	end
	end
end

fn_Ve = function(up)
	return function()
	local y, u, n, m, g, q, b, o, l, _, d, t, r, s, i, x, c, v, p, j, w, e
	o = 104
	while true do
		if o <= 2 then
			s, b, u = s(b)
			s, b, u = iter(s, b, u)
			d, x = s(b, u)
			u = d
			o = (((u == nil) and (26 - o)) or (103))
		elseif o >= 3 and o <= 6 then
			c = 1
			t, j = task, (j + c)
			t, o, c = 0.001, (78 - o), t.wait
		elseif o >= 7 and o <= 9 then
			o, c = (49 - o), c(t, r)
		elseif o == 10 then
			u = u(d, x)
			g = CFrame
			x, g = g.new, 0
			o, q, v = 222, g, y
		elseif o >= 11 and o <= 19 then
			w = 104
			o = ((c and (197)) or (53))
		elseif o >= 20 and o <= 23 then
			o, r = 244, (r + d)
		elseif o == 24 then
			b = up[4].value
			d, s = b, b.AssemblyLinearVelocity
			u, o, x = d.Position, (240 / o), 0.05
			d = (s * x)
			d, b = CFrame, (u + d)
			q, d, u = up[4].value, b, d.new
			g = q.CFrame
			x = g.LookVector
			x = (b + x)
		elseif o >= 25 and o <= 35 then
			o = ((c and (232)) or (o + 170))
		elseif o == 36 then
			c = up[1].value
			o = ((c and (41)) or 42)
		elseif o >= 37 and o <= 41 then
			r, c = "Bomb", up[9].value
			t, o, c = c, 7, c.FindFirstChild
		elseif o == 42 then
			o = ((c and (203)) or (212))
		elseif o >= 43 and o <= 52 then
			o, r, w, s, y = (8008 / o), 0, 32, up[5].value, ipairs
		elseif o >= 53 and o <= 73 then
			t = up[4].value
			c = t.CFrame
			y, b = c.Position, up[3].value
			o, s = (215 - o), b.Position
			r = (y - s)
			t, y = r.Magnitude, table
			r, s, y = y.insert, t, up[5].value
		elseif o >= 74 and o <= 84 then
			c(t)
			t = up[4].value
			c = (not t)
			o = ((c and (12)) or (182 - o))
		elseif o == 85 then
			o, y = 142, table
			s, y, r = 1, up[5].value, y.remove
		elseif o >= 86 and o <= 90 then
			v = v(_)
			o, p = 231, CFrame
			_, p = p.new, 0
			l, e = (-1), p
		elseif o >= 91 and o <= 102 then
			o, i, _ = 229, true, task
			v, _ = _.wait, 0.02
		elseif o == 103 then
			g = x.limit
			o = (((r <= g) and (o + 132)) or (319 - o))
		elseif o == 104 then
			o, n, i, j, m = 36, 9, false, 0, 94
		elseif o >= 105 and o <= 108 then
			t = up[11].value
			o, c = 12, (not t)
		elseif o >= 109 and o <= 126 then
			x = x()
			v = Enum
			q = v.RaycastFilterType
			g = q.Blacklist
			x.FilterType = g
			p, v, q = up[6].value, up[9].value, {}
			_ = p.Character
			o, q[1], q[2] = 240, v, _
			g = q
			x.FilterDescendantsInstances = g
			q, _ = d.Position, up[11].value
			v = _.Position
			q, g, p = workspace, (q - v), _
			_, l, e = p.Position, g.Magnitude, g.Unit
			q, v, p, e = q.Raycast, q, (e * l), x
		elseif o >= 127 and o <= 142 then
			r(y, s)
			o = (((w < s) and (30672 / o)) or (194 - o))
		elseif o >= 143 and o <= 161 then
			y, s, b = y(s)
			y, s, b = iter(y, s, b)
			u, d = y(s, b)
			b = u
			o = (((b == nil) and (247)) or (174 - o))
		elseif o >= 162 and o <= 196 then
			r(y, s)
			r, y = (#y), 3
			o = (((r > y) and (247 - o)) or (52))
		elseif o == 197 then
			c = nil
			c, up[2].value = false, c
			c, up[10].value = up[8].value, c
			o = ((c and (230)) or (35))
		elseif o >= 198 and o <= 202 then
			v, w = up[11].value, 176
			v.CFrame = d
			v, up[3].value = (not i), c
			o = ((v and (o + (-102))) or (36))
		elseif o == 203 then
			o, t = 212, 100
			c = (j < t)
		elseif o >= 204 and o <= 211 then
			c = nil
			up[8].value = c
			return
		elseif o == 212 then
			o = ((c and (4)) or (197))
		elseif o >= 213 and o <= 216 then
			d, x = s(b, u)
			u = d
			o = (((u == nil) and (24)) or (103))
		elseif o >= 217 and o <= 222 then
			x = x(g, q, v)
			g, d = RaycastParams, (u * x)
			o, x = (348 - o), g.new
		elseif o >= 223 and o <= 229 then
			v(_)
			o = (((w >= _) and (8244 / o)) or (o + (-217)))
		elseif o == 230 then
			o, c = (8050 / o), up[11].value
		elseif o == 231 then
			_ = _(p, e, l)
			d = (v * _)
			o = (((w >= p) and (432 - o)) or (241))
		elseif o == 232 then
			t, o, c = up[8].value, 205, up[11].value
			c.CFrame = t
		elseif o >= 233 and o <= 235 then
			y = x.offset
			o = (((n <= m) and (259 - o)) or (2820 / o))
		elseif o >= 236 and o <= 240 then
			q = q(v, _, p, e)
			o = ((q and (57840 / o)) or (48240 / o))
		elseif o >= 241 and o <= 243 then
			o, _ = 90, CFrame
			v, _ = _.new, q.Position
		elseif o == 244 then
			u, d = y(s, b)
			b = u
			o = (((b == nil) and (o + 3)) or (264 - o))
		elseif o >= 245 then
			o, s = (494 / o), up[5].value
			y = (#s)
			s, b, r, y = ipairs, up[7].value, (r / y), 0
		else
			break
		end
	end
	end
end

fn_Kf = function(up)
	return function()
	local c, q, r, o, _, b, k, g, n, p, m, s, j, i, l, a, d
	o = 29
	while true do
		if o == 11 then
			o = ((k and (72)) or (121))
		elseif o >= 12 and o <= 13 then
			i, j = i()
			l = {}
			c = l
			o = ((j and (227)) or (244))
		elseif o >= 14 and o <= 21 then
			a, r = 0, (#c)
			o = (((r == a) and (o + 134)) or (219))
		elseif o == 22 then
			j = task
			o, j, i = 87, 0.2, j.wait
		elseif o == 29 then
			n, o, q = 113, 219, 240
		elseif o == 47 then
			o = (10293 / o)
			b(k, d, m)
		elseif o >= 48 and o <= 52 then
			k(d, m)
			o = (((_ < p) and (173 - o)) or (209))
		elseif o >= 53 and o <= 55 then
			o = ((r and (11495 / o)) or (18))
		elseif o >= 56 and o <= 69 then
			r = r()
			o = ((r and (205)) or (148 - o))
		elseif o >= 70 and o <= 71 then
			a, s = (#c), 0
			r = (a > s)
			o = ((r and (14140 / o)) or (190))
		elseif o == 72 then
			d = table
			o, m, k, d = (124 - o), b, d.insert, c
		elseif o >= 73 and o <= 85 then
			a = up[2].value
			r = a.Character
			a = r
			o = ((a and (123)) or (235))
		elseif o == 87 then
			i(j)
			o = (((g > j) and 219) or 11)
		elseif o >= 88 and o <= 89 then
			o, m, k, d = (8722 / o), j, up[3].value, b
		elseif o >= 90 and o <= 92 then
			l = true
			o = (((q >= n) and (70)) or (184 - o))
		elseif o >= 93 and o <= 96 then
			a = nil
			a, up[12].value = false, a
			a, up[13].value = up[8].value, a
			o = ((a and (119)) or (219))
		elseif o >= 97 and o <= 109 then
			o, k = 11, k(d, m)
		elseif o >= 110 and o <= 118 then
			o, r = 56, up[7].value
		elseif o == 119 then
			a = nil
			o, up[8].value = (338 - o), a
		elseif o == 120 then
			k = k(d)
			o = ((k and (209 - o)) or (o + (-109)))
		elseif o == 121 then
			s, b = l(r, a)
			a = s
			o = (((a == nil) and (244)) or (372 - o))
		elseif o == 122 then
			o, i = 13, up[4].value
		elseif o >= 123 and o <= 128 then
			o, b, s, a = (o + 6), "HumanoidRootPart", r, r.FindFirstChild
		elseif o >= 129 and o <= 143 then
			o, a = (364 - o), a(s, b)
		elseif o == 144 then
			o = ((r and (85)) or (219))
		elseif o >= 145 and o <= 152 then
			r = up[13].value
			o = ((r and (194)) or (o + (-8)))
		elseif o >= 153 and o <= 155 then
			o = ((b and (32240 / o)) or (33945 / o))
		elseif o >= 156 and o <= 163 then
			return
		elseif o >= 164 and o <= 185 then
			b = s
			o = (((g <= _) and (o + (-25))) or (121))
		elseif o == 186 then
			o, r = 55, l
		elseif o >= 187 and o <= 190 then
			o = ((r and (o + (-4))) or (55))
		elseif o >= 191 and o <= 197 then
			o, r = (27936 / o), up[12].value
		elseif o >= 198 and o <= 201 then
			a, s = a()
			b = a
			o = ((b and (180)) or (30690 / o))
		elseif o == 202 then
			a = up[13].value
			o, r = 190, (not a)
		elseif o >= 203 and o <= 205 then
			a = up[6].value
			o, l = (o + (-135)), (r <= a)
		elseif o >= 206 and o <= 208 then
			o, m, d, b, k = (255 - o), r, s, up[14].value, a
		elseif o == 209 then
			r, o, a, _, g = c[1], 198, up[10].value, 198, 176
		elseif o == 211 then
			j = j()
			i = (not j)
			o = ((i and 22) or (122))
		elseif o >= 212 and o <= 214 then
			l, r, a = l(r)
			l, r, a = iter(l, r, a)
			s, b = l(r, a)
			a = s
			o = (((a == nil) and (244)) or (o + 37))
		elseif o == 219 then
			i, _, p = up[1].value, 27, 234
			o = ((i and 250) or (163))
		elseif o == 227 then
			r, o, l = i, 214, pairs
		elseif o == 230 then
			o = 211
			i(j)
			j = up[9].value
		elseif o == 235 then
			o = ((a and (22560 / o)) or (51465 / o))
		elseif o >= 236 and o <= 244 then
			r, l = up[5].value, true
			o = ((r and (354 - o)) or (o + (-174)))
		elseif o == 250 then
			g, j = 4, task
			o, i, j = 230, j.wait, 0.1
		elseif o >= 251 then
			k, o, d = up[11].value, 120, b
		else
			break
		end
	end
	end
end

fn_Xe = function(up)
	return function()
	local s, d, v, a, q, j, i, t, _, c, w, l, o, r, u, k, g, m, p, b
	o = 56
	while true do
		if o <= 7 then
			o, m = (728 / o), up[6].value
		elseif o == 17 then
			u = task
			o, b, u = 81, u.wait, 0.01
		elseif o == 24 then
			u, k, w = up[1].value, 14, 122
			b = u.Character
			u = (not b)
			o = ((u and 93) or (209))
		elseif o == 36 then
			i = i(j, c, t)
			i = {value = i}
			j = 0
			j = {value = j}
			c = false
			o, c = 96, {value = c}
			t, r, s, a = false, fn__f(), fn_Ye({h[1], j, i}), fn_af({h[1], i, c})
		elseif o >= 37 and o <= 41 then
			m = m(g)
			o = ((m and (6474 / o)) or (o + (-32)))
		elseif o == 42 then
			v()
			o = (((k <= w) and (o + 54)) or (66 - o))
		elseif o >= 43 and o <= 54 then
			o = 96
			b(u)
		elseif o == 55 then
			o, _ = 169, up[5].value
			v = (not _)
		elseif o == 56 then
			o, j = 36, Vector3
			j, t, c, i = 116.876785, 34.0727844, 47, j.new
		elseif o == 71 then
			o, u = (2769 / o), b.HumanoidRootPart
			d, m, g = u.Position, r, b
		elseif o == 81 then
			o = 236
			b(u)
			u = up[4].value
		elseif o >= 82 and o <= 87 then
			t, v = false, (not c.value)
			o = ((v and (19401 / o)) or (21315 / o))
		elseif o >= 88 and o <= 92 then
			return
		elseif o == 93 then
			o = ((u and (250)) or (71))
		elseif o >= 94 and o <= 95 then
			o = (9120 / o)
			v()
		elseif o == 96 then
			b, l = up[2].value, 147
			o = ((b and 17) or (90))
		elseif o >= 97 and o <= 99 then
			d = d(m, g)
			o, u = (o + (-6)), (not d)
		elseif o >= 100 and o <= 104 then
			o = 210
			m, g = m()
			v, q = m, up[3].value
		elseif o >= 105 and o <= 139 then
			o = 96
			u()
		elseif o >= 140 and o <= 141 then
			o, t = (237 - o), false
		elseif o >= 142 and o <= 153 then
			u = task
			u, o, b = 0.2, (201 - o), u.wait
		elseif o >= 154 and o <= 166 then
			t, g, o, v = true, u.CFrame, 211, Vector3
			v, _, q = 0, 60, v.new
			p = v
		elseif o >= 167 and o <= 208 then
			o = ((v and (87)) or (310 - o))
		elseif o == 209 then
			d, o, m, g = b.FindFirstChild, 99, b, "HumanoidRootPart"
		elseif o == 210 then
			q = q(v)
			p, _ = 0, (#q)
			v = (_ > p)
			o = ((v and (o + (-155))) or (169))
		elseif o == 211 then
			q = q(v, _, p)
			m = (g + q)
			u.CFrame = m
			g = task
			m, o, g = g.wait, 217, 0.1
		elseif o >= 212 and o <= 222 then
			m(g)
			o = (((l >= v) and (20832 / o)) or (1519 / o))
		elseif o == 223 then
			o, v = (o + (-181)), a
		elseif o == 236 then
			u = u()
			b = (not u)
			o = ((b and (153)) or 24)
		elseif o >= 237 and o <= 245 then
			o, v = (o + (-150)), s
		elseif o >= 246 then
			d = task
			o, u = (34750 / o), d.wait
		else
			break
		end
	end
	end
end

fn_ge = function(up)
	return function()
	local u, c, j, L, i, G, J, x, d, n, q, b, E, p, r, C, B, t, H, e, K, k, a, I, s, _, g, w, f, v, N, A, M, m, D, l, y
	N = 236
	while true do
		if N <= 9 then
			N = ((q and (167 - N)) or (1242 / N))
		elseif N >= 10 and N <= 16 then
			g, C = 56, 81
			N = ((n and (29)) or (N + 91))
		elseif N == 17 then
			I = I(q)
			_, H = 0, (#I)
			q = (H > _)
			N = ((q and (2516 / N)) or (9))
		elseif N >= 18 and N <= 19 then
			y(s)
			N = (((B <= s) and (192 - N)) or (252 - N))
		elseif N >= 20 and N <= 26 then
			N, I = 48, I(q, H, _)
			d = (L + I)
			s.CFrame = d
			L = task
			L, d = 0.2, L.wait
		elseif N >= 27 and N <= 29 then
			q, H, _ = w, m, u
			N = (((g <= C) and (107)) or (204 - N))
		elseif N >= 30 and N <= 34 then
			i = 60
			c, i = (i - m), 2
			n = (c * i)
			u = (u + n)
			N = (((g >= i) and (74)) or (127 - N))
		elseif N >= 35 and N <= 44 then
			N, M, A, d = 227, y, y.FindFirstChild, "HumanoidRootPart"
		elseif N == 45 then
			a = a(f, b, v)
			b = w.UserId
			f = j[b]
			N = ((f and (210)) or (4185 / N))
		elseif N >= 46 and N <= 48 then
			N = 233
			d(L)
		elseif N == 49 then
			J, k = 1, 8
			w = J
			N = (((k ~= k) and (115 - N)) or (129))
		elseif N >= 50 and N <= 52 then
			N, D = 114, D(m, a)
		elseif N >= 53 and N <= 56 then
			N, M = 207, M()
			d, L = r, y
		elseif N >= 57 and N <= 59 then
			N, s = (N + (-40)), task
			s, y = 0.2, s.wait
		elseif N >= 60 and N <= 61 then
			s, l, g = up[4].value, 53, 6
			y = s.Character
			s = (not y)
			N = ((s and (64)) or (37))
		elseif N >= 62 and N <= 63 then
			N = (169 - N)
			y()
			s = up[2].value
		elseif N == 64 then
			g, l = 170, 133
			N = ((s and (199 - N)) or (95))
		elseif N == 65 then
			g, l = 217, 215
			N = ((p and (146)) or (233))
		elseif N >= 66 and N <= 72 then
			N = ((E and (5016 / N)) or (11946 / N))
		elseif N == 73 then
			N = (((J > k) and (66)) or (257 - N))
		elseif N >= 74 and N <= 75 then
			C, n, g = 45, 16, 73
			N = (((f > n) and (5846 / N)) or (198))
		elseif N >= 76 and N <= 78 then
			k = (A - E)
			w, J = 2, k.Magnitude
			k = (J < w)
			N = ((k and (235 - N)) or (172 - N))
		elseif N == 79 then
			c = 2
			n = (f * c)
			u = (u + n)
			N = (((l < c) and (114)) or (198))
		elseif N >= 80 and N <= 88 then
			a = w.Character
			m = a.HumanoidRootPart
			D = m.Position
			a = (A - D)
			f, m = Vector3, a.Magnitude
			f, a = 0, f.new
			N, b = 45, f
			v = b
		elseif N == 89 then
			N = (((w ~= w) and (21538 / N)) or (12549 / N))
		elseif N == 90 then
			d, L = d()
			N, I, q = 17, up[3].value, d
		elseif N >= 91 and N <= 94 then
			g, f, v = 89, w.UserId, {}
			v.pos = D
			v.time = M
			b = v
			j[f] = b
			v, f = (A - D), a.Magnitude
			u, b, v, n = 0, v.Unit, a.Unit, 60
			N = (((m < n) and (34)) or (167 - N))
		elseif N == 95 then
			N, s = (151 - N), y.HumanoidRootPart
			M, A = tick, s.Position
		elseif N == 96 then
			N = ((k and (343 - N)) or (17376 / N))
		elseif N >= 97 and N <= 104 then
			p, e, J = p(e)
			p, e, J = iter(p, e, J)
			k, w = p(e, J)
			J = k
			N = (((J == nil) and (105)) or (205))
		elseif N == 105 then
			p = q
			N = ((p and (256 - N)) or (65))
		elseif N == 106 then
			s = s()
			y = (not s)
			N = ((y and (59)) or (61))
		elseif N == 107 then
			k, w = p(e, J)
			J = k
			N = (((J == nil) and (105)) or (205))
		elseif N == 108 then
			N, v = 93, (D - f)
			a = (v / b)
		elseif N >= 109 and N <= 114 then
			N = ((D and (N + (-30))) or (107))
		elseif N == 115 then
			return
		elseif N == 116 then
			J = (p - A)
			J, e = 3, J.Magnitude
			N = (((e > J) and (5684 / N)) or (N + (-50)))
		elseif N >= 117 and N <= 128 then
			q, K, L = Vector3, true, s.CFrame
			H, q, N, I = 20, 0, (152 - N), q.new
			_ = q
		elseif N == 129 then
			N = (((w > 0) and (221)) or (89))
		elseif N >= 130 and N <= 132 then
			N = (360 - N)
			a(f)
		elseif N >= 133 and N <= 134 then
			N, x, d = (N + (-43)), 71, up[6].value
		elseif N == 135 then
			A = task
			N, s = (N + 77), A.wait
		elseif N >= 136 and N <= 137 then
			N, m = 202, 8
			D, f = (J / m), p
			m, a, b = A.Lerp, A, D
		elseif N == 138 then
			K, q = false, {}
			j = q
			N = (((g <= l) and (126)) or (32154 / N))
		elseif N >= 139 and N <= 140 then
			N = (((J < k) and (66)) or (349 - N))
		elseif N >= 141 and N <= 142 then
			N = (((w <= 0) and (242)) or (234))
		elseif N == 143 then
			n, N, c, i = v.Dot, 199, v, b
		elseif N >= 144 and N <= 146 then
			N, w, J, e, k, G, p = 249, L, q, A, I, 149, up[7].value
		elseif N == 147 then
			p = K
			N = (((g <= l) and (9555 / N)) or (36456 / N))
		elseif N == 148 then
			H = up[5].value
			N, q = (157 - N), (not H)
		elseif N >= 149 and N <= 151 then
			g, e, l = 41, 10, 205
			p = (_ > e)
			N = ((p and (65)) or (N + (-4)))
		elseif N == 152 then
			t = t()
			N, r = 233, fn_he()
		elseif N >= 153 and N <= 155 then
			n = (u > _)
			N = ((n and (16)) or (36735 / N))
		elseif N >= 156 and N <= 158 then
			q, _, l = nil, math, 198
			H, N, _, p, e = _.huge, (260 - N), 0, pairs, I
		elseif N == 159 then
			w, D = (M - t), 1
			k = (w > D)
			N = (((G >= D) and (15264 / N)) or (N + (-66)))
		elseif N >= 160 and N <= 173 then
			N, D, a = 52, w.Character, "HumanoidRootPart"
			D, m = D.FindFirstChild, D
		elseif N >= 174 and N <= 180 then
			c = 50
			K, u = true, (u + c)
			N = (((G > c) and (155)) or (334 - N))
		elseif N >= 181 and N <= 183 then
			E = s.Position
			N = (((g > l) and (233)) or (228))
		elseif N == 184 then
			N = (((w <= 0) and (N + (-44))) or (209))
		elseif N >= 185 and N <= 194 then
			k = k(w)
			s.CFrame = k
			t = M
			N = (((x < D) and (N + (-39))) or (181))
		elseif N >= 195 and N <= 198 then
			n = 5
			N = (((f > n) and (341 - N)) or (353 - N))
		elseif N == 199 then
			n = n(c, i)
			c = 0.7
			N = (((n > c) and (374 - N)) or (44178 / N))
		elseif N == 200 then
			N, a = 131, a(f, b)
			s.CFrame = a
			f = task
			a, f = f.wait, 0.02
		elseif N >= 201 and N <= 202 then
			m = m(a, f, b)
			f = CFrame
			f, N, v, a = m, 200, (p - A), f.new
			b = v.Unit
			b = (m + b)
		elseif N >= 203 and N <= 205 then
			D = w.Character
			N = ((D and (173)) or (114))
		elseif N >= 206 and N <= 208 then
			d = d(L)
			N = ((d and (126)) or (340 - N))
		elseif N == 209 then
			N = (((w ~= w) and (275 - N)) or (234))
		elseif N == 210 then
			v = w.UserId
			b = j[v]
			n, f = w.UserId, b.pos
			u = j[n]
			v = u.time
			b, v = (M - v), 0
			N = (((b > v) and (22680 / N)) or (N + (-117)))
		elseif N >= 211 and N <= 212 then
			N = (N + 21)
			s()
		elseif N >= 213 and N <= 221 then
			N = (((J > k) and (66)) or (N + (-132)))
		elseif N == 222 then
			c = 0.3
			N = (((n > c) and (56166 / N)) or (155))
		elseif N >= 223 and N <= 227 then
			A = A(M, d)
			s = (not A)
			N = (((g <= l) and (N + (-163))) or (93))
		elseif N == 228 then
			N, s, G = (N + (-165)), task, 247
			y = s.wait
		elseif N == 229 then
			J = (J + w)
			N = (((w > 0) and (N + (-156))) or (413 - N))
		elseif N == 233 then
			y = up[1].value
			N = ((y and (228)) or 115)
		elseif N == 234 then
			m = up[1].value
			D = (not m)
			N = ((D and (66)) or (371 - N))
		elseif N == 235 then
			N, w = (N + (-41)), w(D, m, a)
			w = (p + w)
		elseif N == 236 then
			B, E, K = 228, {}, false
			N, t, j, E = 152, tick, E, nil
		elseif N >= 237 and N <= 241 then
			c = 20
			n = (u > c)
			N = ((n and (248)) or (N + (-221)))
		elseif N == 242 then
			N = (((J < k) and (308 - N)) or (234))
		elseif N >= 243 and N <= 247 then
			w = CFrame
			D, k = Vector3, w.new
			D, m, w = 0, 2, D.new
			N, a = (482 - N), D
		elseif N == 248 then
			n = (m < H)
			N = (((g <= C) and (26536 / N)) or (3968 / N))
		elseif N == 249 then
			p = p(e, J, k, w)
			N = ((p and (116)) or (58017 / N))
		elseif N >= 250 then
			N, c = (39215 / N), 25
			u = (u + c)
		else
			break
		end
	end
	end
end

fn_vf = function(up)
	return function()
	local i, e, n, r, j, l, q, a, b, c, d, _, m, o, k, g
	o = 145
	while true do
		if o <= 10 then
			r, a = j(c, l)
			l = r
			o = (((l == nil) and (o + 211)) or (o + 51))
		elseif o >= 11 and o <= 37 then
			d, o, k = a, 51, up[6].value
		elseif o == 38 then
			o, b, e, k = (179 - o), a.GetDebugId, tostring, a
		elseif o >= 39 and o <= 60 then
			k(d)
			o = (((g >= q) and (10)) or (145))
		elseif o >= 61 and o <= 83 then
			b = up[1].value
			e = (not b)
			o = ((e and (13481 / o)) or (38))
		elseif o == 84 then
			j, o, i = workspace, (o + 97), up[2].value
		elseif o == 99 then
			return
		elseif o >= 100 and o <= 141 then
			o, b = 172, pack(b(k))
		elseif o == 145 then
			o, g, q = 221, 243, 207
		elseif o == 170 then
			k = k(d, m)
			o = ((k and (o + 39)) or (180 - o))
		elseif o >= 171 and o <= 174 then
			e = e(unpack(b))
			d = up[4].value
			d, k = nil, d[e]
			b = (k ~= d)
			k = (not b)
			o = ((k and (o + (-142))) or (255))
		elseif o == 175 then
			n, j, _ = 98, task, 149
			o, i, j = 227, j.wait, 0.3
		elseif o >= 176 and o <= 181 then
			o, i = (42354 / o), i(j)
			j, c = pairs, i
		elseif o >= 182 and o <= 189 then
			k(d, m)
			o = (((n >= _) and (48195 / o)) or (1890 / o))
		elseif o >= 190 and o <= 209 then
			m, o, k, d = a, 189, up[5].value, e
		elseif o == 221 then
			i = up[1].value
			o = ((i and (175)) or 99)
		elseif o >= 222 and o <= 233 then
			i(j)
			j = up[1].value
			i = (not j)
			o = ((i and (o + (-128))) or (311 - o))
		elseif o == 234 then
			j, c, l = j(c)
			j, c, l = iter(j, c, l)
			r, a = j(c, l)
			l = r
			o = (((l == nil) and (455 - o)) or (61))
		elseif o >= 235 then
			m, o, k, d = a, (o + (-85)), up[3].value, e
		else
			break
		end
	end
	end
end

fn_He = function(up)
	return function()
	local c, _, i, g, b, d
	_ = 100
	while true do
		if _ == 100 then
			i, d = up[1].value, game
			g, _, c = d, 196, d.PlaceId
			i, g, d, b = i.TeleportToPlaceInstance, up[2].value, g.JobId, i
		elseif _ == 196 then
			i(b, c, d, g)
			return
		else
			break
		end
	end
	end
end

fn_yf = function(up)
	return function()
	local c, g, a, e, j, i, _, d
	_ = 204
	while true do
		if _ == 34 then
			d = d(g)
			e = math
			a, _, e = e.floor, 214, i
		elseif _ == 95 then
			_, i = 34, i(j)
			g, j, d = "ping", up[2].value, up[3].value
		elseif _ == 180 then
			j(c, d)
			return
		elseif _ == 204 then
			d = up[1].value
			c = d.Network
			_, j = 95, c.ServerStatsItem
			i = j["Data Ping"]
			i, j = i.GetValue, i
		elseif _ == 214 then
			a = a(e)
			e = " ms"
			g = (a .. e)
			d, _, j, c = (d .. g), 180, j.SetTitle, j
		else
			break
		end
	end
	end
end

fn_Af = function(up)
	return function()
	local e, i, c, g, k, _, l, d, j, a
	_ = 121
	while true do
		if _ == 15 then
			j, _, i = up[4].value, 193, ipairs
			j, c = j.GetPlayers, j
		elseif _ == 84 then
			e = up[6].value
			a = (g ~= e)
			_ = ((a and (102)) or 147)
		elseif _ == 97 then
			l, g = i(j, c)
			c = l
			_ = (((c == nil) and 103) or 84)
		elseif _ >= 98 and _ <= 102 then
			_, a = (14994 / _), g.Character
		elseif _ == 103 then
			i, a, c = up[5].value, _G, {}
			a, g = "Arabic", a.SelectedLanguage
			l = (g == a)
			_ = ((l and (247)) or (167))
		elseif _ == 121 then
			d, i, _, k = 129, up[1].value, 211, 243
		elseif _ >= 122 and _ <= 140 then
			i(j, c)
			return
		elseif _ == 147 then
			_ = ((a and 188) or 97)
		elseif _ == 167 then
			k, d = 6, 21
			_ = ((l and (208)) or (40080 / _))
		elseif _ == 188 then
			a, _, e = up[3].value, 205, g.Character
		elseif _ == 193 then
			_, j = 212, pack(j(c))
		elseif _ == 205 then
			_ = 97
			a(e)
		elseif _ >= 206 and _ <= 208 then
			c.Title = l
			l = ""
			_, c.Content = 140, l
			l = 3
			c.Duration = l
			i, j = i.Notify, i
		elseif _ == 211 then
			i()
			i, j = up[2].value, 0
			_ = (((i > j) and 15) or (103))
		elseif _ == 212 then
			i, j, c = i(unpack(j))
			i, j, c = iter(i, j, c)
			l, g = i(j, c)
			c = l
			_ = (((c == nil) and (103)) or 84)
		elseif _ == 240 then
			l = "Reach enabled"
			_ = (((k > d) and (343 - _)) or (_ + (-32)))
		elseif _ >= 241 then
			l = "تم تفعيل الريتش"
			_ = (((k > d) and (167)) or (350 - _))
		else
			break
		end
	end
	end
end

fn_Bf = function(up)
	return function()
	local _, c
	_ = 163
	while true do
		if _ == 163 then
			_, c = 168, up[1].value
		elseif _ == 168 then
			c()
			return
		else
			break
		end
	end
	end
end

fn_ue = function(up)
	return function()
	local j, a, g, e, i, k, c, l, n, m, d, o
	o = 88
	while true do
		if o <= 13 then
			d, k = 35, 82
			o = ((i and (140 - o)) or (3302 / o))
		elseif o >= 14 and o <= 25 then
			o = ((e and (2461 / o)) or (82))
		elseif o == 26 then
			o, l = (6110 / o), l(n)
			n = 0.15
			c = (l * n)
			c, i, j = up[3].value, (j + c), pairs
		elseif o >= 27 and o <= 79 then
			return
		elseif o == 80 then
			e = a.Parent
			o = (((k <= d) and (o + 123)) or (23))
		elseif o >= 81 and o <= 82 then
			n, a = j(c, l)
			l = n
			o = (((l == nil) and (230)) or (o + 23))
		elseif o == 88 then
			d, j, k = 132, up[1].value, 7
			i = (not j)
			o = ((i and (13)) or (175))
		elseif o >= 89 and o <= 106 then
			m, e, g = 9, a, 84
			o = ((e and (185 - o)) or (23))
		elseif o == 107 then
			a.Transparency = i
			o = (((m < g) and (82)) or (80))
		elseif o >= 108 and o <= 174 then
			i, d, k = up[2].value, 130, 174
			o = ((i and (203)) or (46))
		elseif o >= 175 and o <= 202 then
			c = up[1].value
			j = c.Parent
			i = (not j)
			o = (((k < d) and (2275 / o)) or (46))
		elseif o == 203 then
			o, i = 227, up[2].value
			i, j = i.Disconnect, i
		elseif o >= 204 and o <= 227 then
			i(j)
			i = nil
			up[2].value = i
			o = (((k < d) and (28829 / o)) or (46))
		elseif o >= 228 and o <= 230 then
			return
		elseif o >= 231 and o <= 234 then
			n = n()
			o, a = 26, 2
			n = (n * a)
		elseif o == 235 then
			j, c, l = j(c)
			j, c, l = iter(j, c, l)
			n, a = j(c, l)
			l = n
			o = (((l == nil) and (54050 / o)) or (340 - o))
		elseif o >= 236 then
			o, n, j = (o + (-21)), math, 0.45
			n, l = tick, n.sin
		else
			break
		end
	end
	end
end

fn_ye = function(up)
	return function()
	local j, s, _, g, t, r, d, n, c, p, k, q, a, e, m, i, b, o
	o = 81
	while true do
		if o <= 0 then
			a = false
			r.CanCollide = a
			o = (((p < e) and (88 - o)) or (180 - o))
		elseif o >= 1 and o <= 6 then
			j = up[9].value
			i = (not j)
			o = (((n >= _) and (58)) or (o + 50))
		elseif o >= 7 and o <= 10 then
			o, c = 108, Vector3
			t, j, c = 0, c.new, 1
			r = t
		elseif o >= 11 and o <= 13 then
			j = j(c, t)
			o = ((j and (114 - o)) or (858 / o))
		elseif o >= 14 and o <= 16 then
			b, o, a, s = "Run", 107, up[2].value, up[9].value
		elseif o == 17 then
			p, o, j, i, e = 218, 64, up[3].value, pairs, 147
		elseif o >= 18 and o <= 22 then
			b, o, s, a = "Idle", (o + 92), up[9].value, up[2].value
		elseif o == 23 then
			c = Vector3
			j, c = c.new, 0
			o, r, t = 199, 1, c
		elseif o >= 24 and o <= 25 then
			a, s = up[6].value, "jump"
			o = (((a ~= s) and (269 - o)) or (o + 35))
		elseif o == 26 then
			k = Enum
			b = k.HumanoidStateType
			s = b.GetUp
			o, a = 193, (t == s)
		elseif o == 27 then
			s, a = "idle", up[6].value
			o = (((a ~= s) and (19)) or (60))
		elseif o >= 28 and o <= 32 then
			s, a = "fall", up[6].value
			o = (((a ~= s) and (o + 100)) or (60))
		elseif o == 33 then
			b, k, p = a.Magnitude, 0, 21
			o = (((b > k) and (238)) or (5874 / o))
		elseif o >= 34 and o <= 42 then
			b = b(k, d, m)
			s.MaxForce = b
			b = up[4].value
			o, s.Parent = 33, b
		elseif o == 43 then
			j = j(c, t)
			o = ((j and (430 / o)) or (o + 198))
		elseif o == 44 then
			o, d, b, m = 211, s.Unit, up[9].value, false
			b, k = b.Move, b
		elseif o >= 45 and o <= 48 then
			a = (not c)
			o = ((a and (o + 150)) or (187))
		elseif o >= 49 and o <= 56 then
			r, j = Enum, up[7].value
			o, t = (235 - o), r.KeyCode
			c, t, j = j, t.S, j.IsKeyDown
		elseif o == 57 then
			s, o, a, b = up[9].value, (221 - o), up[2].value, "Fall"
		elseif o >= 58 and o <= 59 then
			n, _ = 148, 51
			o = ((i and (6844 / o)) or (o + 46))
		elseif o >= 60 and o <= 63 then
			_, s, n = 84, up[8].value, 164
			a = s.flyA
			o = ((a and (170)) or (237))
		elseif o == 64 then
			i, j, c = i(j)
			i, j, c = iter(i, j, c)
			t, r = i(j, c)
			c = t
			o = (((c == nil) and (168)) or (98))
		elseif o >= 65 and o <= 73 then
			r, j = Enum, up[7].value
			t = r.KeyCode
			j, c, o, t = j.IsKeyDown, j, (109 - o), t.D
		elseif o == 74 then
			j = j(c, t, r)
			i = (i + j)
			o = (((p >= r) and (o + (-18))) or (308 - o))
		elseif o == 75 then
			o, d = (19050 / o), d(m, g, q)
			k, m, b = b, false, b.Move
		elseif o >= 76 and o <= 77 then
			b = Enum
			s = b.HumanoidStateType
			a = s.Landed
			r = (t == a)
			o = (((p >= e) and (12397 / o)) or (13244 / o))
		elseif o == 78 then
			t = t(r)
			b = Enum
			s = b.HumanoidStateType
			a = s.Running
			r = (t == a)
			o = ((r and (o + 15)) or (177 - o))
		elseif o == 81 then
			_, n, j = 13, 250, up[1].value
			i = (not j)
			o = ((i and (58)) or (6))
		elseif o == 83 then
			s(b)
			o = (((n > _) and (192)) or (329 - o))
		elseif o >= 84 and o <= 86 then
			o = ((a and (0 / o)) or (180))
		elseif o >= 87 and o <= 88 then
			k = Enum
			b = k.HumanoidStateType
			s = b.Jumping
			a = (t == s)
			o = ((a and (16984 / o)) or (26))
		elseif o >= 89 and o <= 91 then
			j = j(c, t, r)
			o, i = 66, (i + j)
		elseif o >= 92 and o <= 93 then
			o = ((r and (161)) or (7161 / o))
		elseif o >= 94 and o <= 98 then
			a = r
			o = ((a and (169)) or (86))
		elseif o == 99 then
			b = Enum
			s = b.HumanoidStateType
			a = s.RunningNoPhysics
			r = (t == a)
			o = (((n < _) and (93)) or (169))
		elseif o >= 100 and o <= 101 then
			o, c = (192 - o), Vector3
			j, t, c = c.new, 0, (-1)
			r = t
		elseif o >= 102 and o <= 104 then
			j = up[4].value
			o, i = (o + 14), (not j)
		elseif o >= 105 and o <= 106 then
			return
		elseif o == 107 then
			a(s, b)
			o, a = 60, "run"
			up[6].value = a
		elseif o == 108 then
			j = j(c, t, r)
			i = (i + j)
			o = (((e < t) and (6)) or (349 - o))
		elseif o >= 109 and o <= 113 then
			a(s, b)
			a = "idle"
			up[6].value = a
			o = (((p <= e) and (171 - o)) or (252))
		elseif o >= 114 and o <= 117 then
			b = b(k, d, m)
			s = b
			k, b = 0, s.Magnitude
			o = (((b > k) and (158 - o)) or (262 - o))
		elseif o == 118 then
			o = ((i and (o + 65)) or (235))
		elseif o >= 119 and o <= 120 then
			j = j(c, t)
			o = ((j and (252)) or (176 - o))
		elseif o == 121 then
			a = (not r)
			o = ((a and (174)) or (142))
		elseif o >= 122 and o <= 128 then
			o, k = (o + 127), Instance
			k, b = "BodyVelocity", k.new
		elseif o == 129 then
			t = up[9].value
			r, o, t = t, (10062 / o), t.GetState
		elseif o >= 130 and o <= 132 then
			o, b, s, a = (27720 / o), "Fall", up[9].value, up[2].value
		elseif o >= 133 and o <= 138 then
			e, p, a = 81, 73, c
			o = ((a and (o + 86)) or (207))
		elseif o == 139 then
			o = ((c and (29607 / o)) or (311 - o))
		elseif o >= 140 and o <= 141 then
			b = b(k, d, m)
			s.Velocity = b
			o = (((p >= k) and (o + (-35))) or (81))
		elseif o == 142 then
			_, n = 197, 247
			o = ((a and (32)) or (229))
		elseif o >= 143 and o <= 149 then
			b, m = up[9].value, Vector3
			d, m = m.new, 0
			o, g = (223 - o), m
			q = g
		elseif o == 150 then
			r, j = Enum, up[7].value
			o, t = (1950 / o), r.KeyCode
			t, c, j = t.A, j, j.IsKeyDown
		elseif o >= 151 and o <= 152 then
			i = i(j, c, t)
			j = up[5].value
			o = ((j and (201)) or (38760 / o))
		elseif o >= 153 and o <= 159 then
			a = a(s, b)
			o = ((a and (246)) or (192))
		elseif o == 160 then
			t = t(r, a)
			o, c.CFrame = (390 - o), t
		elseif o >= 161 and o <= 163 then
			e, b, n, p, _ = 121, up[8].value, 206, 19, 28
			s = b.flyA
			a = (not s)
			o = ((a and (19481 / o)) or (22379 / o))
		elseif o == 164 then
			a(s, b)
			a = "fly"
			up[6].value = a
			o = (((n < _) and (356 - o)) or (60))
		elseif o >= 165 and o <= 167 then
			a(s, b)
			a = "idle"
			up[6].value = a
			o = (((p >= e) and (38775 / o)) or (60))
		elseif o == 168 then
			_, n, j, e = 68, 50, up[8].value, 15
			i = j.shiftLockA
			o = ((i and (249)) or (230))
		elseif o == 169 then
			a = r.Parent
			o = (((n <= _) and (32617 / o)) or (o + (-83)))
		elseif o >= 170 and o <= 171 then
			s, a = true, up[9].value
			o, a.PlatformStand = 243, s
			k, b = i.X, j.RightVector
			k, m, s = j.LookVector, i.Z, (b * k)
			d = (-m)
			b = (k * d)
			k, a, s = "FlyVelocity", (s + b), up[4].value
			b, s = s, s.FindFirstChild
		elseif o >= 172 and o <= 173 then
			a, s = up[6].value, "idle"
			o = (((a ~= s) and (387 - o)) or (232 - o))
		elseif o == 174 then
			k = Enum
			o, b = 142, k.HumanoidStateType
			s = b.Freefall
			a = (t == s)
		elseif o >= 175 and o <= 178 then
			k = Vector3
			k, b = 0, k.new
			m, o, d = k, 141, k
		elseif o == 179 then
			j = j(c, t)
			o = ((j and (23)) or (329 - o))
		elseif o == 180 then
			t, r = i(j, c)
			c = t
			o = (((c == nil) and (o + (-12))) or (278 - o))
		elseif o >= 181 and o <= 186 then
			return
		elseif o == 187 then
			o = ((a and (27)) or (60))
		elseif o >= 188 and o <= 192 then
			d, k = i.X, j.RightVector
			b, d, g = (k * d), j.LookVector, i.Z
			m = (-g)
			o, k = 114, (d * m)
			k, s = Vector3, (b + k)
			k, b, d, m = s.X, k.new, 0, s.Z
		elseif o == 193 then
			o = ((a and (4825 / o)) or (26248 / o))
		elseif o >= 194 and o <= 198 then
			o, a = (385 - o), r
		elseif o == 199 then
			j = j(c, t, r)
			o, i = (o + (-49)), (i + j)
		elseif o >= 200 and o <= 201 then
			j = up[5].value
			o, j, c = 226, j.GetMoveVector, j
		elseif o >= 202 and o <= 207 then
			o = ((a and (48024 / o)) or (9936 / o))
		elseif o >= 208 and o <= 210 then
			a(s, b)
			a = "fall"
			up[6].value = a
			o = (((n <= _) and (172)) or (60))
		elseif o >= 211 and o <= 212 then
			o = 106
			b(k, d, m)
		elseif o == 213 then
			a, s = up[6].value, "fly"
			o = (((a ~= s) and (57)) or (12780 / o))
		elseif o >= 214 and o <= 215 then
			b, o, a, s = "Idle", (o + (-50)), up[2].value, up[9].value
		elseif o >= 216 and o <= 221 then
			o, t = (o + (-61)), t(r, a, s)
			r, c, j = CFrame, up[4].value, (c + t)
			t, a = r.lookAt, c
			a, r = j, a.Position
		elseif o == 222 then
			a = r
			o = (((n < _) and (45954 / o)) or (93))
		elseif o >= 223 and o <= 226 then
			j = j(c)
			i = j
			o = (((n < _) and (467 - o)) or (424 - o))
		elseif o >= 227 and o <= 229 then
			_, a, n = 220, (not r), 22
			o = ((a and (88)) or (193))
		elseif o == 230 then
			i, o, p, c = up[9].value, 152, 212, up[8].value
			j = c.gSpeed
			i.WalkSpeed = j
			j = Vector3
			j, i = 0, j.new
			t, c = j, j
		elseif o >= 231 and o <= 232 then
			a, s = up[6].value, "run"
			o = (((a ~= s) and (15)) or (60))
		elseif o >= 233 and o <= 234 then
			t, r = i.Z, 0
			o, c = (30186 / o), (t ~= r)
		elseif o == 235 then
			j = up[8].value
			i = j.noclipA
			o = ((i and (17)) or (o + (-67)))
		elseif o >= 236 and o <= 237 then
			n, s, _, a = 226, false, 223, up[9].value
			a.PlatformStand = s
			b, a = "FlyVelocity", up[4].value
			a, o, s = a.FindFirstChild, 159, a
		elseif o == 238 then
			k, m = a.Unit, up[8].value
			d = m.gSpeed
			b = (k * d)
			s.Velocity = b
			o = (((n > _) and (344 - o)) or (27))
		elseif o >= 239 and o <= 241 then
			p, n, e, _, t = 93, 48, 88, 135, workspace
			c = t.CurrentCamera
			r, t, j = 0, i.X, c.CFrame
			c = (t ~= r)
			o = ((c and (129)) or (o + (-7)))
		elseif o >= 242 and o <= 243 then
			s = s(b, k)
			b = (not s)
			o = ((b and (30132 / o)) or (33))
		elseif o >= 244 and o <= 245 then
			s, o, a, b = up[9].value, 248, up[2].value, "Jump"
		elseif o == 246 then
			s, o, b = a.Destroy, (329 - o), a
		elseif o >= 247 and o <= 248 then
			a(s, b)
			o, a = (308 - o), "jump"
			up[6].value = a
		elseif o == 249 then
			o, t = (o + (-28)), workspace
			c = t.CurrentCamera
			j = c.CFrame
			i, t = j.LookVector, up[4].value
			r, c = Vector3, t.Position
			a, r, s, t = 0, i.X, i.Z, r.new
		elseif o >= 250 and o <= 251 then
			b = b(k)
			b, s = "FlyVelocity", b
			s.Name = b
			k = Vector3
			k, b = 100000, k.new
			d = k
			o, m = (10542 / o), d
		elseif o == 252 then
			c = Vector3
			c, j = 0, c.new
			r, o, t = (-1), 74, c
		elseif o >= 253 and o <= 254 then
			o = (o + (-148))
			b(k, d, m)
		elseif o >= 255 then
			r, j = Enum, up[7].value
			t = r.KeyCode
			c, o, t, j = j, (30600 / o), t.W, j.IsKeyDown
		else
			break
		end
	end
	end
end

fn_xe = function(up)
	return function()
	local d, _, i, g, b, c
	_ = 95
	while true do
		if _ <= 29 then
			_, i = (2756 / _), up[2].value
		elseif _ == 30 then
			b = b(c)
			g = Enum
			_, d = (_ + 208), g.HumanoidStateType
			c = d.Freefall
			i = (b ~= c)
		elseif _ == 95 then
			i = up[1].value
			_ = ((i and (26)) or (106))
		elseif _ >= 106 and _ <= 151 then
			_ = ((i and (340 - _)) or (152))
		elseif _ == 152 then
			_ = ((i and (209)) or (390 - _))
		elseif _ >= 153 and _ <= 209 then
			b = up[2].value
			c, _, b = b, 30, b.GetState
		elseif _ >= 210 and _ <= 227 then
			return
		elseif _ >= 228 and _ <= 237 then
			_, c = 152, up[3].value
			b = c.flyA
			i = (not b)
		elseif _ == 238 then
			_ = ((i and (254)) or (227))
		elseif _ >= 239 then
			i, b = up[2].value, true
			i.UseJumpPower = b
			c = up[3].value
			b = c.gJump
			i.JumpPower = b
			_, b = (57658 / _), true
			i.Jump = b
		else
			break
		end
	end
	end
end

fn_of = function(up)
	return function(i)
	local a, k, _, e, d, l, c, b, p, o, g, j
	o = 217
	while true do
		if o <= 7 then
			c, a = i.UserInputType, Enum
			p = a.UserInputType
			l = p.MouseMovement
			j = (c == l)
			o = ((j and (174)) or (192))
		elseif o >= 8 and o <= 155 then
			l, c = up[2].value, i.Position
			p, c, j = UDim2, up[4].value, (c - l)
			e, l = up[3].value, p.new
			a = e.X
			p, k = a.Scale, e
			o, b = 218, k.X
			b, e = j.X, b.Offset
			a, b = (e + b), k.Y
			e, d = b.Scale, k
			k = d.Y
			b, k = k.Offset, j.Y
			b = (b + k)
		elseif o >= 156 and o <= 174 then
			o = ((j and (155)) or (231))
		elseif o >= 175 and o <= 192 then
			a, c = Enum, i.UserInputType
			o, p = 174, a.UserInputType
			l = p.Touch
			j = (c == l)
		elseif o == 217 then
			g, _, j = 215, 141, up[1].value
			o = ((j and (7)) or (174))
		elseif o == 218 then
			l = l(p, a, e, b)
			c.Position = l
			o = (((g <= _) and (33790 / o)) or (231))
		elseif o >= 219 then
			return
		else
			break
		end
	end
	end
end

fn_pf = function(up)
	return function(i)
	local b, g, a, k, c, l, j, _
	_ = 123
	while true do
		if _ <= 88 then
			b, k = 243, 35
			_ = ((j and (89)) or (_ + 19))
		elseif _ == 89 then
			j = true
			_, up[1].value, j = (18957 / _), j, i.value.Position
			c, up[2].value = up[3].value, j
			j = c.Position
			j, l, up[4].value = i.value.Changed, fn_qf({i, h[1]}), j
			c, j = j, j.Connect
		elseif _ >= 90 and _ <= 122 then
			return
		elseif _ == 123 then
			i = {value = i}
			c, a = i.value.UserInputType, Enum
			g = a.UserInputType
			l = g.MouseButton1
			j = (c == l)
			_ = ((j and (83)) or (253))
		elseif _ >= 124 and _ <= 213 then
			j(c, l)
			_ = (((b >= k) and (_ + (-111))) or (83))
		elseif _ >= 214 then
			a, c = Enum, i.value.UserInputType
			g = a.UserInputType
			l = g.Touch
			_, j = 83, (c == l)
		else
			break
		end
	end
	end
end

fn_Cf = function()
	return function()
	local _, b, e, c
	_ = 220
	while true do
		if _ == 83 then
			e = pack(e(b, c))
			return unpack(e)
		elseif _ == 220 then
			_, e, c = 83, game, "https://discord.com/api/v10/invites/uRtbxxxrau?with_counts=true"
			b, e = e, e.HttpGet
		else
			break
		end
	end
	end
end

fn_Fe = function(up)
	return function()
	local _, c, e, b
	_ = 231
	while true do
		if _ == 71 then
			e(b, c)
			return
		elseif _ == 231 then
			_, e, c = 71, up[1].value, true
			b, e = e, e.FireServer
		else
			break
		end
	end
	end
end

fn_Je = function(up)
	return function()
	local k, e, i, b, a, j, c, l, g, _
	_ = 174
	while true do
		if _ <= 4 then
			l(g, a, e)
			_ = (((b >= k) and (78)) or (230))
		elseif _ == 6 then
			_ = ((l and (230)) or 78)
		elseif _ == 32 then
			_, l = 6, c
		elseif _ == 78 then
			l = "idle"
			up[3].value = l
			return
		elseif _ == 136 then
			b, k = 87, 30
			_ = ((l and 32) or 6)
		elseif _ == 174 then
			i, _, j = up[1].value, 252, up[2].value
		elseif _ >= 175 and _ <= 230 then
			e, _, l, up[4].value, g, a = c, 4, up[5].value, i, i, j
		elseif _ == 247 then
			_, l = 136, j
		elseif _ == 252 then
			i, j, c = i(j)
			l = i
			_ = ((l and 247) or 136)
		else
			break
		end
	end
	end
end

fn_Ke = function(up)
	return function()
	local b, e, _
	_ = 185
	while true do
		if _ == 159 then
			e()
			return
		elseif _ == 185 then
			b = task
			_, b, e = 246, 1, b.wait
		elseif _ == 246 then
			_ = 159
			e(b)
			e = up[1].value
		else
			break
		end
	end
	end
end

fn_Jf = function(up)
	return function()
	local d, a, c, _, e, j, i
	_ = 237
	while true do
		if _ <= 34 then
			_, i = 247, up[2].value
		elseif _ >= 35 and _ <= 236 then
			return
		elseif _ == 237 then
			a, e, j = 185, 121, up[1].value
			d, i = Enum, j.UserInputState
			c = d.UserInputState
			j = c.End
			_ = (((i == j) and (34)) or (141))
		elseif _ >= 238 then
			i()
			_ = (((a <= e) and (237)) or (34827 / _))
		else
			break
		end
	end
	end
end

fn_ke = function(up)
	return function()
	local b, e, c, d, _
	_ = 167
	while true do
		if _ == 74 then
			b = pack(b(c, d))
			return unpack(b)
		elseif _ == 167 then
			c, _, e = up[1].value, 227, game
			e, b = e.HttpGet, e
		elseif _ == 227 then
			_, e = 74, e(b, c)
			b, d = up[2].value, e
			b, c = b.JSONDecode, b
		else
			break
		end
	end
	end
end

fn_le = function(up)
	return function()
	local b, e, c, d, _
	_ = 198
	while true do
		if _ == 182 then
			e(b, c, d)
			return
		elseif _ == 198 then
			c, e, d = up[2].value, up[1].value, up[3].value
			_, e, b = 182, e.Teleport, e
		else
			break
		end
	end
	end
end

fn_ee = function(up)
	return function()
	local e, _, c, b, d
	_ = 90
	while true do
		if _ == 47 then
			e(b, c, d)
			return
		elseif _ == 90 then
			d, c, _, e = up[3].value, up[2].value, 47, up[1].value
			b, e = e, e.ComputeAsync
		else
			break
		end
	end
	end
end

fn_Me = function(up)
	return function()
	local b, d, g, _, e
	_ = 111
	while true do
		if _ <= 35 then
			b, e = up[2].value, up[1].value
			e.CFrame = b
			_ = (((d < g) and (111)) or (98))
		elseif _ >= 36 and _ <= 98 then
			return
		elseif _ == 111 then
			d, e, g = 150, up[1].value, 111
			_ = ((e and (35)) or (98))
		else
			break
		end
	end
	end
end

fn_se = function(up)
	return function()
	local e, _, b
	_ = 164
	while true do
		if _ == 0 then
			e(b)
			return
		elseif _ == 164 then
			_, e = 0, up[1].value
			e, b = e.CaptureController, e
		else
			break
		end
	end
	end
end

fn_re = function(up)
	return function()
	local e, c, _, d, b
	_ = 107
	while true do
		if _ == 107 then
			_, d, e = 205, Vector2, up[1].value
			c = d.new
		elseif _ == 205 then
			_, c = 238, pack(c())
			b, e = e, e.ClickButton2
		elseif _ == 238 then
			e(b, unpack(c))
			return
		else
			break
		end
	end
	end
end

fn_Ue = function(up)
	return function()
	local b, g, i, a, j, c, d, e, _
	_ = 54
	while true do
		if _ <= 13 then
			i, j = up[1].value, false
			i.CastShadow = j
			j = "Plastic"
			i.Material = j
			j = 0
			i.Reflectance = j
			j = ""
			i.MaterialVariant = j
			_ = (((g > a) and (2041 / _)) or (87))
		elseif _ >= 14 and _ <= 21 then
			_, i = (_ + 189), up[1].value
			j, i = i, i.Destroy
		elseif _ == 22 then
			j, i = false, up[1].value
			i.Enabled = j
			_ = (((g >= a) and (157)) or (166 - _))
		elseif _ >= 23 and _ <= 25 then
			i = i(j, c)
			_ = ((i and (22)) or (246 - _))
		elseif _ >= 26 and _ <= 39 then
			j, i = 0, up[1].value
			i.TextureId = j
			_ = (((a > j) and (157)) or (113))
		elseif _ >= 40 and _ <= 46 then
			_, c, i = 47, "Trail", up[1].value
			j, i = i, i.IsA
		elseif _ == 47 then
			i = i(j, c)
			_ = (((g >= a) and (271 - _)) or (258 - _))
		elseif _ >= 48 and _ <= 50 then
			i, j = up[1].value, 1
			_, i.BlastPressure = (207 - _), j
			i.BlastRadius = j
		elseif _ == 54 then
			g, _, i, a, c = 201, 233, up[1].value, 78, "Model"
			i, j = i.IsA, i
		elseif _ == 57 then
			g, a, _, i, c, e, b = 143, 59, 107, up[1].value, "Debris", 213, 255
			j, i = i, i.IsA
		elseif _ >= 58 and _ <= 59 then
			i = i(j, c)
			_ = ((i and (184)) or (240))
		elseif _ >= 60 and _ <= 65 then
			_, d, j = (16510 / _), "MeshPart", up[1].value
			c, j = j, j.IsA
		elseif _ >= 66 and _ <= 76 then
			_, i = (182 - _), i(j, c)
		elseif _ == 77 then
			i = i(j, c)
			_ = ((i and (6545 / _)) or (234 - _))
		elseif _ >= 78 and _ <= 85 then
			i = up[1].value
			_, j, i = (8245 / _), i, i.Destroy
		elseif _ == 86 then
			i = i(j, c)
			_ = ((i and (87)) or (188))
		elseif _ >= 87 and _ <= 94 then
			_ = ((i and (172)) or (_ + 151))
		elseif _ == 95 then
			c, i = "Explosion", up[1].value
			_, j, i = 226, i, i.IsA
		elseif _ >= 96 and _ <= 97 then
			i(j)
			_ = (((e < b) and (254 - _)) or (65))
		elseif _ == 98 then
			i, c, _, g = up[1].value, "Decal", 86, 71
			i, j = i.IsA, i
		elseif _ >= 99 and _ <= 106 then
			_, i, c = 77, up[1].value, "MaterialVariant"
			i, j = i.IsA, i
		elseif _ == 107 then
			i = i(j, c)
			_ = ((i and (_ + (-87))) or (221 - _))
		elseif _ >= 108 and _ <= 113 then
			_ = ((i and (_ + 31)) or (208 - _))
		elseif _ == 114 then
			i, c = up[1].value, "Attachment"
			_, i, j = 248, i.IsA, i
		elseif _ == 115 then
			i, c = up[1].value, "Sparkles"
			_, j, i = (_ + (-46)), i, i.IsA
		elseif _ >= 116 and _ <= 138 then
			_, i = (210 - _), i(j, c)
		elseif _ == 139 then
			c, g, a, i = "Beam", 205, 44, up[1].value
			j, _, i = i, (164 - _), i.IsA
		elseif _ >= 140 and _ <= 142 then
			i = i(j, c)
			_ = ((i and (206 - _)) or (182))
		elseif _ == 143 then
			i, c = up[1].value, "Smoke"
			_, i, j = (310 - _), i.IsA, i
		elseif _ >= 144 and _ <= 155 then
			i, j = up[1].value, false
			_, i.Enabled = (_ + 13), j
		elseif _ == 156 then
			i, _, c = up[1].value, 141, "BasePart"
			j, i = i, i.IsA
		elseif _ >= 157 and _ <= 158 then
			return
		elseif _ == 159 then
			_, j, i = (316 - _), false, up[1].value
			i.Enabled = j
		elseif _ >= 160 and _ <= 167 then
			i = i(j, c)
			_ = (((g < a) and (143)) or (41917 / _))
		elseif _ >= 168 and _ <= 171 then
			j, i = false, up[1].value
			i.CastShadow = j
			i.DoubleSided = j
			j = "Performance"
			i.RenderFidelity = j
			j = 10385902758728956
			i.TextureID = j
			_ = (((g >= j) and (236 - _)) or (26847 / _))
		elseif _ == 172 then
			i, _, j = up[1].value, 157, 1
			i.Transparency = j
		elseif _ >= 173 and _ <= 182 then
			g, a = 245, 72
			_ = ((i and (13)) or (_ + (-84)))
		elseif _ >= 183 and _ <= 184 then
			_ = ((i and (435 - _)) or (143))
		elseif _ == 185 then
			i = i(j, c)
			_ = ((i and (31635 / _)) or (41440 / _))
		elseif _ >= 186 and _ <= 189 then
			c, _, i = "Texture", (_ + (-65)), up[1].value
			i, j = i.IsA, i
		elseif _ >= 190 and _ <= 193 then
			_, i = 184, i(j, c)
		elseif _ == 194 then
			i = i(j, c)
			_ = ((i and (42098 / _)) or (57))
		elseif _ >= 195 and _ <= 209 then
			i(j)
			_ = (((g < a) and (65)) or (157))
		elseif _ == 210 then
			j, i = false, up[1].value
			_, i.Visible = (367 - _), j
		elseif _ == 211 then
			_ = ((i and (159)) or (139))
		elseif _ >= 212 and _ <= 213 then
			i(j)
			_ = (((g < a) and (311 - _)) or (33441 / _))
		elseif _ == 214 then
			i = i(j, c)
			_ = ((i and (211)) or (43))
		elseif _ >= 215 and _ <= 220 then
			_, i = (46221 / _), up[1].value
			j, i = i, i.Destroy
		elseif _ == 221 then
			c, a, i, _, g = "SurfaceAppearance", 214, up[1].value, (_ + (-27)), 234
			j, i = i, i.IsA
		elseif _ >= 222 and _ <= 224 then
			_, c, i = 237, "SpecialMesh", up[1].value
			i, j = i.IsA, i
		elseif _ >= 225 and _ <= 226 then
			i = i(j, c)
			_ = ((i and (50)) or (470 - _))
		elseif _ >= 227 and _ <= 231 then
			_, g, a, c, i = 59, 83, 47, "Fire", up[1].value
			j, i = i, i.IsA
		elseif _ == 233 then
			i = i(j, c)
			_ = ((i and (245)) or (156))
		elseif _ == 237 then
			i = i(j, c)
			_ = ((i and (39)) or (468 - _))
		elseif _ == 238 then
			a, _, i, c = 88, 185, up[1].value, "MeshPart"
			i, j = i.IsA, i
		elseif _ >= 239 and _ <= 240 then
			_, i, c = (45600 / _), up[1].value, "SpotLight"
			j, i = i, i.IsA
		elseif _ >= 241 and _ <= 244 then
			i, a, c, g = up[1].value, 79, "ParticleEmitter", 52
			_, i, j = (52216 / _), i.IsA, i
		elseif _ == 245 then
			i, j = up[1].value, "Disabled"
			i.LevelOfDetail = j
			j = "Nonatomic"
			i.ModelStreamingMode = j
			_ = (((g <= a) and (35035 / _)) or (402 - _))
		elseif _ >= 246 and _ <= 248 then
			i = i(j, c)
			_ = ((i and (210)) or (354 - _))
		elseif _ >= 249 and _ <= 251 then
			_ = ((i and (_ + (-138))) or (28865 / _))
		elseif _ >= 252 then
			j = j(c, d)
			_, i = 182, (not j)
		else
			break
		end
	end
	end
end

fn_Te = function(up)
	return function()
	local _, b, e
	_ = 163
	while true do
		if _ == 163 then
			_, e = 252, up[1].value
			e, b = e.Destroy, e
		elseif _ == 252 then
			e(b)
			return
		else
			break
		end
	end
	end
end

fn_ef = function(up)
	return function()
	local b, d, i, m, e, n, j, l, a, c, _
	_ = 216
	while true do
		if _ <= 5 then
			d = 91
			_ = ((n and (206 - _)) or (_ + 29))
		elseif _ >= 6 and _ <= 24 then
			_, n, l = (3768 / _), j, j.GetState
		elseif _ == 25 then
			return
		elseif _ >= 26 and _ <= 34 then
			return
		elseif _ >= 35 and _ <= 47 then
			l = (not c)
			_ = (((d < m) and (10152 / _)) or (215))
		elseif _ >= 48 and _ <= 57 then
			j = up[2].value
			i = j.Character
			j = (not i)
			_ = ((j and (5928 / _)) or (186))
		elseif _ >= 58 and _ <= 104 then
			return
		elseif _ == 105 then
			return
		elseif _ >= 106 and _ <= 123 then
			return
		elseif _ >= 124 and _ <= 156 then
			b = Enum
			e = b.HumanoidStateType
			_, a = (129 - _), e.Jumping
			n = (l == a)
		elseif _ == 157 then
			l = l(n)
			b = Enum
			e = b.HumanoidStateType
			a = e.Freefall
			n = (l == a)
			_ = ((n and (5)) or (281 - _))
		elseif _ >= 158 and _ <= 186 then
			c, j, _, l = i, i.FindFirstChild, (45942 / _), "Humanoid"
		elseif _ >= 187 and _ <= 201 then
			a = Vector3
			e, n = c.Velocity, a.new
			b, a, e = c.Velocity, e.X, 50
			_, b = 204, b.Z
		elseif _ >= 202 and _ <= 203 then
			c = c(l, n)
			l = (not j)
			_ = ((l and (417 - _)) or (47))
		elseif _ == 204 then
			n = n(a, e, b)
			c.Velocity = n
			_ = (((d >= e) and (34)) or (216))
		elseif _ >= 205 and _ <= 214 then
			l, n = j.Health, 0
			_ = (((l <= n) and (25)) or (232 - _))
		elseif _ == 215 then
			_ = ((l and (120)) or (208))
		elseif _ == 216 then
			m, d, j = 22, 162, up[1].value
			i = (not j)
			_ = ((i and (105)) or (57))
		elseif _ >= 217 then
			j = j(c, l)
			n, _, c, l = "HumanoidRootPart", 202, i.FindFirstChild, i
		else
			break
		end
	end
	end
end

fn__f = function()
	return function(i)
	local a, q, j, o, e, n, p, k, b, m, g, d, c, l
	o = 174
	while true do
		if o <= 14 then
			k = true
			return k
		elseif o >= 15 and o <= 32 then
			c = c(l, p)
			j = (not c)
			o = (((q <= n) and (4288 / o)) or (51))
		elseif o >= 33 and o <= 50 then
			o, c = 221, c(l)
			l, p = ipairs, c
		elseif o == 51 then
			j = false
			return j
		elseif o >= 52 and o <= 134 then
			o = ((j and (51)) or (o + 116))
		elseif o >= 135 and o <= 173 then
			e, b = l(p, a)
			a = e
			o = (((a == nil) and (185)) or (39283 / o))
		elseif o == 174 then
			n, j, q = 162, (not i), 51
			o = ((j and (134)) or (190))
		elseif o >= 175 and o <= 185 then
			l = false
			return l
		elseif o >= 186 and o <= 220 then
			p, o, c, l = "HumanoidRootPart", 32, i.FindFirstChild, i
		elseif o == 221 then
			l, p, a = l(p)
			l, p, a = iter(l, p, a)
			e, b = l(p, a)
			a = e
			o = (((a == nil) and (40885 / o)) or (462 - o))
		elseif o >= 222 and o <= 229 then
			k = k(d, m, g)
			d = "LavaCopy"
			o = (((k == d) and (14)) or (37327 / o))
		elseif o >= 230 and o <= 241 then
			m, g, k = 1, 8, b.Name
			k, o, d = k.sub, (470 - o), k
		elseif o >= 242 then
			o, j = 38, i.HumanoidRootPart
			c, l = j.GetTouchingParts, j
		else
			break
		end
	end
	end
end

fn_Ye = function(up)
	return function()
	local e, n, a, b, c, d, j, i, _, m, l
	_ = 95
	while true do
		if _ <= 21 then
			l, j, n = up[2].value, i.HumanoidRootPart, 0.1
			c = (l + n)
			n, up[2].value = up[3].value, c
			l, e = n.X, math
			a, _, e = e.cos, 140, up[2].value
		elseif _ >= 22 and _ <= 72 then
			return
		elseif _ == 73 then
			_ = ((j and (71)) or (1533 / _))
		elseif _ == 95 then
			j, m, d = up[1].value, 202, 232
			i = j.Character
			j = (not i)
			_ = ((j and (73)) or (125))
		elseif _ >= 96 and _ <= 124 then
			e = e(b)
			b = 30
			a = (e * b)
			_, l, a = (341 - _), (n + a), Vector3
			n, b, a = a.new, up[3].value, c
			e, b = b.Y, l
		elseif _ == 125 then
			c, n, _, l = i.FindFirstChild, "HumanoidRootPart", 190, i
		elseif _ >= 126 and _ <= 163 then
			a = a(e)
			e = 30
			n = (a * e)
			c, a = (l + n), up[3].value
			n, b = a.Z, math
			e, _, b = b.sin, (_ + (-23)), up[2].value
		elseif _ == 164 then
			a = a(e)
			j.CFrame = a
			return
		elseif _ >= 165 and _ <= 190 then
			c = c(l, n)
			j = (not c)
			_ = (((d > m) and (73)) or (71))
		elseif _ >= 191 then
			n = n(a, e, b)
			e = CFrame
			_, a, e = (388 - _), e.new, n
		else
			break
		end
	end
	end
end

fn_af = function(up)
	return function()
	local j, e, c, _, i, g, a, d
	_ = 248
	while true do
		if _ <= 40 then
			d, g, _, c = i, "HumanoidRootPart", 172, i.FindFirstChild
		elseif _ >= 41 and _ <= 81 then
			d = d(g)
			g = 2
			_ = (((d < g) and (103)) or (131))
		elseif _ >= 82 and _ <= 102 then
			d = d(g)
			j.CFrame = d
			d = true
			up[3].value = d
			return d
		elseif _ == 103 then
			d = true
			up[3].value = d
			return d
		elseif _ >= 104 and _ <= 171 then
			_, g = (10742 / _), CFrame
			d, g = g.new, up[2].value
		elseif _ == 172 then
			c = c(d, g)
			_, j = 186, (not c)
		elseif _ >= 173 and _ <= 185 then
			j = i.HumanoidRootPart
			g, c = math, j.Position
			e, g, d = up[2].value, c.Y, g.abs
			_, a = (14040 / _), e.Y
			g = (g - a)
		elseif _ == 186 then
			_ = ((j and (208)) or (_ + (-6)))
		elseif _ >= 187 and _ <= 208 then
			j = false
			return j
		elseif _ == 248 then
			j = up[1].value
			i = j.Character
			j = (not i)
			_ = ((j and (186)) or (40))
		else
			break
		end
	end
	end
end

fn_he = function()
	return function(i)
	local m, g, j, a, d, l, c, k, b, o, e, n
	o = 252
	while true do
		if o <= 18 then
			l = false
			return l
		elseif o >= 19 and o <= 22 then
			n, o, l, c = "HumanoidRootPart", (1562 / o), i, i.FindFirstChild
		elseif o >= 23 and o <= 70 then
			e, b = l(n, a)
			a = e
			o = (((a == nil) and (18)) or (164 - o))
		elseif o >= 71 and o <= 75 then
			o, c = 231, c(l, n)
			j = (not c)
		elseif o == 76 then
			o, j = 86, i.HumanoidRootPart
			l, c = j, j.GetTouchingParts
		elseif o >= 77 and o <= 79 then
			k = true
			return k
		elseif o >= 80 and o <= 86 then
			o, c = 223, c(l)
			l, n = ipairs, c
		elseif o >= 87 and o <= 112 then
			j = false
			return j
		elseif o == 113 then
			o, g, m, k = 244, 8, 1, b.Name
			d, k = k, k.sub
		elseif o >= 114 and o <= 230 then
			l, n, a = l(n)
			l, n, a = iter(l, n, a)
			e, b = l(n, a)
			a = e
			o = (((a == nil) and (18)) or (113))
		elseif o >= 231 and o <= 243 then
			o = ((j and (25641 / o)) or (17556 / o))
		elseif o == 244 then
			k = k(d, m, g)
			d = "LavaCopy"
			o = (((k == d) and (79)) or (51))
		elseif o == 252 then
			j = (not i)
			o = ((j and (231)) or (22))
		else
			break
		end
	end
	end
end

fn_qf = function(up)
	return function()
	local e, b, _, d, c
	_ = 138
	while true do
		if _ <= 50 then
			return
		elseif _ == 138 then
			b = up[1].value
			d, e = Enum, b.UserInputState
			c = d.UserInputState
			b = c.End
			_ = (((e == b) and (179)) or (50))
		elseif _ >= 139 then
			_, e = 50, false
			up[2].value = e
		else
			break
		end
	end
	end
end

return fn_k()(...) 
