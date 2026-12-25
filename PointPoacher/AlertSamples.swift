// Point Poacher iPhone app v1.1.0 - AlertSamples.swift
// Made-up alerts, one of each kind of card, for the build's own checks and pictures. Nothing here runs in normal use.
import UIKit
import UserNotifications

enum AlertSamples {
    static let all: [(String, String, String)] = [
        ("goal", "GOAL \u{00B7} HAALAND", ##"{"t":"ev","hd":"GOAL + ASSIST","ic":["goal","assist"],"ac":"#00C853","nm":"Haaland","cs":"MCI","cn":"Man City","kit":"MCI","pos":4,"no":"9","l1":"MCI 2 - 1 ARS, 57'","l2":"Assisted by Foden","pt":"+6 PTS","pc":"g","tm":"First XI, Second XI"}"##),
        ("points", "POINTS CONFIRMED \u{00B7} SAKA", ##"{"t":"pts","hd":"POINTS CONFIRMED","ic":["bonus"],"ac":"#F59E0B","nm":"Saka","cs":"ARS","cn":"Arsenal","kit":"ARS","pos":3,"no":"7","l1":"ARS 3 - 0 WHU","bd":[["Played 90 minutes",2],["Goal",5],["Clean sheet",1],["Bonus",3],["Yellow card",-1]],"pt":"10 PTS","pc":"g","tm":"First XI"}"##),
        ("price", "PRICE FALL \u{00B7} BARNES", ##"{"t":"price","hd":"PRICE FALL","ic":["down"],"ac":"#EF4444","nm":"Barnes","cs":"NEW","cn":"Newcastle","kit":"NEW","pos":3,"no":"11","nc":"box:#111111","l1":"Now \u00a36.4m, was \u00a36.5m","l2":"You bought him at \u00a36.3m","pt":"-\u00a30.1m","pc":"r","tm":"First XI"}"##),
        ("kickoff", "KICK-OFF \u{00B7} HUL v IPS", ##"{"t":"ko","hd":"KICK-OFF","ic":["ko"],"ac":"#00C853","h":"HUL","a":"IPS","hn":"Hull City","an":"Ipswich Town","hp":["McBurnie","Belloumi"],"ap":["Emersonn"],"tm":"First XI"}"##),
        ("fulltime", "FULL TIME \u{00B7} LIV 2-2 CHE", ##"{"t":"ft","hd":"FULL TIME","ic":["ft"],"ac":"#8A9BB3","h":"LIV","a":"CHE","hn":"Liverpool","an":"Chelsea","hs":"2","as":"2","pl":"Isak, Wirtz, Palmer","l2":"Points follow once FPL confirms them","tm":"First XI"}"##),
        ("lineups", "LINE-UPS \u{00B7} SUN v NFO", ##"{"t":"ko","hd":"LINE-UPS","ic":["ko"],"ac":"#00C853","h":"SUN","a":"NFO","hn":"Sunderland","an":"Nott'm Forest","l2":"Kick-off 14:00","hx":"1Roefs|2Hume|2Mukiele|2*Alderete|2Reinildo|3Xhaka|3Sadiki|3Le Fee|3Talbi|3Adingra|4*Isidor","ax":"1Sels|2Savona|2Milenkovic|2*Murillo|2Williams|3Anderson|3Sangare|3Ndoye|3*Gibbs-White|3Hudson-Odoi|4Wood","hb":"Patterson|Geertruida|Ballard|Neil|Rigg|Mayenda|Brobbey","ab":"Victor|Morato|Yates|Dominguez|*Hutchinson|Bakwa|Jesus","ao":"Aina","tm":"First XI"}"##),
        ("plan", "GW18 PLAN READY", ##"{"t":"board","ico":"clipboard","hd":"Planner ready","ac":"#D9541F","big":"2 TRANSFERS","sub":"Deadline Sat 26 Dec, 11:00","rows":[["Barnes out, Mbeumo in","+3.1","g"],["Dalot out, Gabriel in","+1.8","g"],["Captain","Haaland","n"]],"rg":["23","HOURS",0.8]}"##),
        ("rank", "LEAGUE ROUND-UP", ##"{"t":"board","pic":"rank","rk":["2",3,14],"ico":"trophy","hd":"League round-up","ac":"#F59E0B","big":"WORK LEAGUE","sub":"Gameweek 17","rows":[["Your gameweek","71 pts","g"],["Behind the leader","12 pts","o"]]}"##),
        ("subs", "AUTO SUB", ##"{"t":"board","pic":"subs","sb":[["Semenyo","BOU",3,"24","","Bournemouth","Rice","ARS",3,"41","","Arsenal"]],"ico":"swap","hd":"Auto sub","ac":"#16A34A","big":"SEMENYO ON","sub":"Rice did not play","rows":[["Semenyo","+9 pts","g"],["First XI","68 pts","n"]]}"##),
        ("prediction", "PREDICTIONS \u{00B7} GW17", ##"{"t":"board","pic":"pred","pr":[["You",14,2,"y",1],["App",12,1,"a",0],["Market",9,1,"b",0]],"ico":"chart","hd":"Predictions, GW17","ac":"#8B5CF6","big":"YOU WON THE WEEK","sub":"14 points from 10 matches"}"##)
    ]

    static var deadline: AlertCard { AlertCard.deadline(gw: 18, mins: 180, when: "Sat 26 Dec, 11:00", test: false) }

    static func alert(_ title: String, _ json: String) -> UNNotificationContent? {
        guard let a = Art(json: json), let card = AlertCard.build(a) else { return nil }
        let n = UNMutableNotificationContent()
        n.title = title
        n.body = AlertCard.words(a)
        n.sound = AlertLook.sound(true)
        AlertLook.dress(n, card)
        return n
    }
}
