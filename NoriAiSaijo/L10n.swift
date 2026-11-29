import Foundation

/// Lightweight in-app localization so the language can be switched instantly from the app.
struct L10n {
    let lang: AppLanguage

    func callAsFunction(_ key: String) -> String {
        guard let entry = L10n.table[key] else { return key }
        return entry[lang.index]
    }

    func f(_ key: String, _ args: CVarArg...) -> String {
        String(format: self(key), arguments: args)
    }

    // [ja, en, zh]
    static let table: [String: [String]] = [
        // Tabs & roles
        "tab.home": ["ホーム", "Home", "首页"],
        "tab.find": ["探す", "Find", "查找"],
        "tab.create": ["運行登録", "Offer", "发布"],
        "tab.trips": ["マイトリップ", "My Trips", "我的行程"],
        "tab.community": ["ランキング", "Leaderboard", "排行榜"],
        "role.driver": ["ドライバー", "Driver", "司机"],
        "role.passenger": ["同乗者", "Passenger", "乘客"],
        "account.switch": ["アカウント切替（デモ）", "Switch Account (Demo)", "切换账号（演示）"],
        "language": ["言語", "Language", "语言"],
        "settings.reset": ["デモデータを初期化", "Reset Demo Data", "重置演示数据"],

        // Home
        "home.hello": ["こんにちは、%@さん", "Hello, %@", "你好，%@"],
        "home.demoBanner": ["デモ：%@として操作中", "Demo: signed in as %@", "演示：以%@身份使用"],
        "home.switchHint": ["右上のアイコンからアカウントと言語を切り替えられます", "Switch accounts and language from the icon at the top right", "可通过右上角图标切换账号和语言"],
        "home.tagline": ["キャンパスをつなぐ相乗り", "Your campus, connected", "连接校园的拼车"],
        "home.sub": ["地球に少しやさしく、ひと乗りずつ。", "A little better for the planet, one ride at a time.", "每一次拼车，都让地球更好一点。"],
        "home.next": ["次の予定", "Next Trip", "下一次行程"],
        "home.none.driver": ["登録中の運行はありません", "You have no rides registered", "暂无已发布的行程"],
        "home.none.passenger": ["予約中の相乗りはありません", "You have no bookings", "暂无预订"],
        "home.find": ["相乗りを探す", "Find a Ride", "查找拼车"],
        "home.create": ["運行を登録する", "Offer a Ride", "发布行程"],

        // Plant
        "plant.title": ["あなたの木", "Your tree", "你的小树"],
        "plant.monthKg": ["今月のCO₂削減量", "CO₂ saved this month", "本月CO₂减排量"],
        "plant.goal": ["目標20 kgの%ld%%", "%ld%% of 20 kg goal", "已完成20 kg目标的%ld%%"],
        "plant.next": ["次の成長まであと%@ kg", "%@ kg to the next stage", "距下一阶段还差%@ kg"],
        "plant.max": ["大きな木に育ちました！", "Fully grown!", "已长成大树！"],
        "plant.stage0": ["たね", "Seed", "种子"],
        "plant.stage1": ["芽", "Sprout", "发芽"],
        "plant.stage2": ["双葉", "Seedling", "幼苗"],
        "plant.stage3": ["苗木", "Sapling", "树苗"],
        "plant.stage4": ["若木", "Young tree", "小树"],
        "plant.stage5": ["大きな木", "Tree", "大树"],
        "plant.sample": ["今月の値にはサンプル履歴を含みます", "Includes sample history for this month", "本月数值包含示例记录"],
        "estimate": ["1 kmあたり0.13 kg-CO₂で推計", "Estimated at 0.13 kg-CO₂ per km", "按每公里0.13 kg-CO₂估算"],

        // Directions & states
        "dir.toCampus": ["大学行き", "To campus", "前往大学"],
        "dir.toStation": ["駅行き", "To station", "前往车站"],
        "state.open": ["受付中", "Open", "可预约"],
        "state.full": ["満席", "Full", "已满"],
        "state.closed": ["締切", "Closed", "已截止"],
        "state.enRoute": ["運行中", "En route", "行驶中"],
        "state.completed": ["完了", "Completed", "已完成"],
        "seats.left": ["残り%ld席", "%ld seats left", "剩余%ld座"],
        "seats": ["予約／定員", "Booked / seats", "已订／座位"],
        "deadline.in": ["締切まで%ld分", "Closes in %ld min", "%ld分钟后截止"],
        "deadline.at": ["%@締切", "Closes %@", "%@截止"],
        "today": ["今日", "Today", "今天"],
        "tomorrow": ["明日", "Tomorrow", "明天"],
        "yesterday": ["昨日", "Yesterday", "昨天"],

        // Find
        "find.title": ["相乗りを探す", "Find a Ride", "查找拼车"],
        "find.empty": ["この方向の運行はまだありません", "No rides in this direction yet", "该方向暂无行程"],
        "find.emptyHint": ["時間をおいて確認するか、反対方向も見てみてください", "Check again later or try the other direction", "请稍后再看，或查看相反方向"],

        // Detail
        "detail.title": ["運行詳細", "Ride Details", "行程详情"],
        "detail.gone": ["この運行は取り消されました", "This ride was cancelled", "该行程已取消"],
        "detail.timeline": ["経由バス停と通過予定時刻", "Stops & Estimated Times", "途经站点与预计时间"],
        "detail.timelineFoot": ["通過時刻は、出発・到着時刻と停留所間の距離から自動で計算しています。", "Times are calculated from the departure and arrival times and the distance between stops.", "经过时间根据出发、到达时间和站点间距离自动计算。"],
        "detail.driver": ["ドライバー", "Driver", "司机"],
        "detail.gift": ["謝礼（現物）", "Thank-You Gift", "答谢礼物"],
        "detail.giftFoot": ["お金のやり取りはしません。乗車時に指定の品物をドライバーに手渡してください。", "No money changes hands. Hand the gift to the driver when you board.", "不涉及金钱往来。上车时请将指定物品交给司机。"],
        "detail.yourStops": ["乗車・降車バス停", "Your Stops", "上下车站点"],
        "detail.pickup": ["乗車", "Pick-up", "上车"],
        "detail.dropoff": ["降車", "Drop-off", "下车"],
        "detail.book": ["予約する", "Book", "预订"],
        "detail.back": ["戻る", "Back", "返回"],
        "detail.booked": ["予約済み", "Booked", "已预订"],
        "detail.bring": ["持っていくもの：%@", "Bring: %@", "请带上：%@"],
        "detail.cancelBooking": ["予約を取り消す", "Cancel Booking", "取消预订"],
        "detail.cancelBookingQ": ["この予約を取り消しますか？", "Cancel this booking?", "要取消此预订吗？"],
        "detail.keep": ["取り消さない", "Keep", "保留"],
        "detail.locked": ["締切後は乗車メンバーとルートが確定し、変更できません。", "After the deadline, passengers and route are fixed and can't be changed.", "截止后乘客和路线已确定，无法更改。"],
        "detail.passengers": ["乗車メンバー", "Passengers", "乘客"],
        "detail.noPassengers": ["まだ予約はありません", "No bookings yet", "暂无预订"],
        "detail.complete": ["運行を完了する（デモ）", "Complete Trip (Demo)", "完成行程（演示）"],
        "detail.cancelTrip": ["運行を取り消す", "Cancel Ride", "取消行程"],
        "detail.cancelTripQ": ["この運行を取り消しますか？予約者に通知されます。", "Cancel this ride? Passengers will be notified.", "要取消此行程吗？将通知乘客。"],
        "detail.boards": ["%@ が乗車", "%@ boards", "%@ 上车"],
        "detail.alights": ["%@ が降車", "%@ gets off", "%@ 下车"],
        "detail.saved": ["CO₂削減量", "CO₂ Saved", "CO₂减排量"],

        // Create
        "create.title": ["運行を登録", "Offer a Ride", "发布行程"],
        "create.direction": ["方向", "Direction", "方向"],
        "create.stops": ["経由するバス停", "Stops on Your Route", "途经站点"],
        "create.stopsFoot": ["大学〜西条駅間の決められたバス停だけを選べます。同乗者はここで乗り降りします。", "Only fixed bus stops between the campus and Saijo Sta. can be used. Passengers board and get off here.", "只能选择大学与西条站之间的固定站点，乘客在这些站点上下车。"],
        "create.times": ["時刻", "Times", "时间"],
        "create.departure": ["出発", "Departure", "出发"],
        "create.arrival": ["到着予定", "Arrival", "预计到达"],
        "create.suggest": ["距離から到着時刻を提案", "Suggest Arrival from Distance", "按距离推算到达时间"],
        "create.deadline": ["予約締切：%@（出発10分前）", "Bookings close at %@ (10 min before departure)", "预约截止：%@（出发前10分钟）"],
        "create.early": ["出発の30〜60分前までの登録をおすすめします。", "We recommend registering 30–60 min before departure.", "建议在出发前30–60分钟发布。"],
        "create.seats": ["空席数：%ld", "Seats: %ld", "空座：%ld"],
        "create.gift": ["希望する謝礼", "Thank-You Gift You'd Like", "希望的答谢"],
        "create.giftKind": ["種類", "Type", "类别"],
        "create.giftItem": ["品物（例：Pocky）", "Item (e.g. Pocky)", "物品（例：Pocky）"],
        "create.submit": ["運行を登録する", "Register Ride", "发布行程"],
        "create.invalid.stops": ["バス停を2つ以上選んでください。", "Choose at least two stops.", "请至少选择两个站点。"],
        "create.invalid.time": ["到着時刻は出発時刻より後にしてください。", "Arrival must be after departure.", "到达时间必须晚于出发时间。"],
        "create.invalid.past": ["予約締切（出発10分前）がすでに過ぎています。", "The booking deadline (10 min before departure) has already passed.", "预约截止时间（出发前10分钟）已过。"],

        // Gifts
        "gift.snack": ["お菓子", "Snack", "零食"],
        "gift.premium": ["プレミアム菓子", "Premium sweets", "高级零食"],
        "gift.food": ["フード", "Food", "食品"],
        "gift.daily": ["日用品", "Daily goods", "日用品"],
        "gift.wishlist": ["ウィッシュリスト", "Wishlist", "愿望清单"],

        // Toasts
        "toast.created": ["運行を登録しました", "Ride registered", "行程已发布"],
        "toast.booked": ["予約しました", "Booked", "预订成功"],
        "toast.cancelled": ["取り消しました", "Cancelled", "已取消"],
        "toast.switched": ["%@ に切り替えました", "Switched to %@", "已切换到 %@"],
        "toast.reset": ["デモデータを初期化しました", "Demo data reset", "演示数据已重置"],

        // My trips
        "trips.title": ["マイトリップ", "My Trips", "我的行程"],
        "trips.upcoming": ["予定", "Upcoming", "即将出发"],
        "trips.past": ["完了", "Completed", "已完成"],
        "trips.empty": ["トリップはまだありません", "No trips yet", "暂无行程"],
        "trips.driving": ["運転", "Driving", "驾驶"],
        "trips.riding": ["同乗", "Riding", "乘车"],

        // Community
        "community.title": ["ランキング", "Leaderboard", "排行榜"],
        "community.header": ["%@ · CO₂削減量", "%@ · CO₂ Saved", "%@ · CO₂减排量"],
        "community.you": ["あなた", "YOU", "你"],
        "community.rank": ["今月はキャンパスで%ld位。あと何回か相乗りすれば順位が上がるかも！", "You're #%ld on campus this month. A few more shared rides could move you up.", "你本月在校园排名第%ld。再多拼几次车就能上升！"],
        "community.sample": ["デモ用のアカウント以外はサンプルデータです。", "Members other than the demo accounts are sample data.", "演示账号以外的成员为示例数据。"],

        // Completion
        "complete.title": ["おつかれさまでした！", "Trip Complete!", "行程完成！"],
        "complete.saved": ["今回の相乗りによるCO₂削減", "CO₂ Saved by This Shared Ride", "本次拼车的CO₂减排"],
        "complete.savedTrip": ["この運行全体で削減したCO₂", "CO₂ saved by this whole trip", "本次行程整体减少的CO₂"],
        "complete.savedYou": ["あなたが1人で運転しなかったことで削減したCO₂", "CO₂ you saved by not driving alone", "你没有单独开车而减少的CO₂"],
        "complete.solo": ["全員が1人で運転した場合", "If everyone drove alone", "如果每人单独开车"],
        "complete.shared": ["相乗りした場合", "With ride-sharing", "拼车时"],
        "complete.diff": ["削減量", "Saved", "减少量"],
        "complete.grew": ["あなたの木：%@", "Your tree: %@", "你的小树：%@"],
        "complete.thanks": ["謝礼の受け渡しを忘れずに：%@", "Don't forget the thank-you gift: %@", "别忘了答谢礼物：%@"],
        "complete.done": ["閉じる", "Done", "完成"],
    ]
}
