import SwiftUI

private let ink = Color(red: 0.15, green: 0.10, blue: 0.28)
private let violet = Color(red: 0.39, green: 0.23, blue: 0.76)
private let lavender = Color(red: 0.94, green: 0.91, blue: 1.00)

struct LedgerItem: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let amount: Double
    let date = Date()
    var incoming: Bool { amount > 0 }
}

enum MainTab: String, CaseIterable {
    case home = "Home", transfer = "Buck Yourself", savings = "Savings", activity = "Activity"
    var icon: String {
        switch self {
        case .home: "house.fill"
        case .transfer: "arrow.left.arrow.right"
        case .savings: "sparkles"
        case .activity: "list.bullet.rectangle"
        }
    }
}

struct ContentView: View {
    @State private var tab: MainTab = .home
    @State private var balance = 4280.50
    @State private var savings = 1250.00
    @State private var transactions = [
        LedgerItem(title: "Payday deposit", subtitle: "Checking • Today", amount: 1850),
        LedgerItem(title: "Cluckin' Bell", subtitle: "Card purchase • Yesterday", amount: -18.75),
        LedgerItem(title: "Ammu-Nation", subtitle: "Card purchase • Dec 26", amount: -240)
    ]
    @State private var recipient = ""
    @State private var transferAmount = ""
    @State private var transferNote = ""
    @State private var showAlert = false
    @State private var alertText = ""
    @State private var goalName = "New ride"
    @State private var goalTarget = 5000.0

    var body: some View {
        ZStack {
            Color(red: 0.965, green: 0.955, blue: 0.985).ignoresSafeArea()
            VStack(spacing: 0) {
                Group {
                    switch tab {
                    case .home: homeView
                    case .transfer: transferView
                    case .savings: savingsView
                    case .activity: activityView
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                tabBar
            }
        }
        .preferredColorScheme(.light)
        .alert("BuckMe", isPresented: $showAlert) {
            Button("OK", role: .cancel) { }
        } message: { Text(alertText) }
    }

    private var header: some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 13).fill(violet).frame(width: 42, height: 42)
                Text("B").font(.system(size: 27, weight: .black, design: .rounded)).foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text("buckme").font(.system(size: 23, weight: .heavy, design: .rounded)).foregroundStyle(ink)
                Text("YOUR MONEY. YOUR MOVE.").font(.system(size: 8, weight: .bold)).tracking(1.3).foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "bell.badge").font(.system(size: 19, weight: .medium)).foregroundStyle(ink)
                .padding(11).background(.white, in: Circle())
        }.padding(.horizontal, 22).padding(.top, 12).padding(.bottom, 18)
    }

    private var homeView: some View {
        ScrollView(showsIndicators: false) {
            header
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 15) {
                    HStack {
                        Label("CHECKING ACCOUNT", systemImage: "creditcard.fill")
                            .font(.system(size: 10, weight: .bold)).tracking(1.2)
                        Spacer()
                        Image(systemName: "ellipsis").font(.title3)
                    }.foregroundStyle(.white.opacity(0.8))
                    Text(balance, format: .currency(code: "USD"))
                        .font(.system(size: 36, weight: .bold, design: .rounded)).foregroundStyle(.white)
                    HStack {
                        Text("••••  ••••  ••••  2048").font(.system(size: 12, weight: .medium, design: .monospaced))
                        Spacer()
                        Text("BUCKME").font(.system(size: 11, weight: .black, design: .rounded)).tracking(1.4)
                    }.foregroundStyle(.white.opacity(0.8))
                }
                .padding(22).background(LinearGradient(colors: [Color(red:0.32,green:0.18,blue:0.66), violet, Color(red:0.55,green:0.38,blue:0.88)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 25))
                .shadow(color: violet.opacity(0.22), radius: 15, y: 8)

                HStack(spacing: 12) {
                    quickAction("Send", icon: "arrow.up.right", tab: .transfer)
                    quickAction("Request", icon: "arrow.down.left", tab: .transfer)
                    quickAction("Savings", icon: "sparkles", tab: .savings)
                    quickAction("Activity", icon: "clock.arrow.circlepath", tab: .activity)
                }
                sectionTitle("Your accounts", action: "See all")
                HStack(spacing: 12) {
                    accountTile("Family Savings", amount: savings, icon: "building.columns.fill", tint: violet)
                    accountTile("Cash pocket", amount: 320, icon: "wallet.pass.fill", tint: Color(red:0.16,green:0.56,blue:0.43))
                }
                sectionTitle("Recent activity", action: "View all", target: .activity)
                VStack(spacing: 0) {
                    ForEach(Array(transactions.prefix(3))) { item in transactionRow(item); if item.id != transactions.prefix(3).last?.id { Divider().padding(.leading, 58) } }
                }.padding(.horizontal, 14).background(.white, in: RoundedRectangle(cornerRadius: 20))
                HStack(spacing: 10) {
                    Image(systemName: "info.circle.fill").foregroundStyle(violet)
                    Text("BuckMe is a fictional, offline demo. No real money moves.").font(.system(size: 11, weight: .medium)).foregroundStyle(.secondary)
                }.padding(.bottom, 20)
            }.padding(.horizontal, 20)
        }
    }

    private var transferView: some View {
        ScrollView {
            header
            VStack(alignment: .leading, spacing: 18) {
                pageHeading("Buck Yourself", subtitle: "Send demo money to someone.")
                VStack(alignment: .leading, spacing: 13) {
                    fieldLabel("RECIPIENT")
                    HStack { Image(systemName: "person").foregroundStyle(violet); TextField("Username or contact", text: $recipient).textInputAutocapitalization(.never) }
                        .padding(15).background(lavender.opacity(0.65), in: RoundedRectangle(cornerRadius: 13))
                    fieldLabel("AMOUNT")
                    HStack(alignment: .firstTextBaseline, spacing: 5) {
                        Text("$").font(.system(size: 25, weight: .semibold)).foregroundStyle(violet)
                        TextField("0.00", text: $transferAmount).keyboardType(.decimalPad).font(.system(size: 30, weight: .bold, design: .rounded))
                    }.padding(15).background(lavender.opacity(0.65), in: RoundedRectangle(cornerRadius: 13))
                    fieldLabel("NOTE (OPTIONAL)")
                    TextField("What's it for?", text: $transferNote).padding(15).background(lavender.opacity(0.65), in: RoundedRectangle(cornerRadius: 13))
                    HStack { Text("Available balance"); Spacer(); Text(balance, format: .currency(code: "USD")).fontWeight(.semibold) }.font(.system(size: 12)).foregroundStyle(.secondary).padding(.top, 3)
                    Button(action: sendMoney) {
                        HStack { Text("Send Buck$"); Image(systemName: "arrow.up.right") }
                            .font(.system(size: 16, weight: .bold)).foregroundStyle(.white).frame(maxWidth: .infinity).padding(17).background(violet, in: RoundedRectangle(cornerRadius: 15))
                    }.padding(.top, 4)
                }.padding(18).background(.white, in: RoundedRectangle(cornerRadius: 22))
            }.padding(.horizontal, 20)
        }
    }

    private var savingsView: some View {
        ScrollView {
            header
            VStack(alignment: .leading, spacing: 18) {
                pageHeading("Family Savings", subtitle: "Put a little aside for the big things.")
                VStack(alignment: .leading, spacing: 10) {
                    Text("TOTAL SAVED").font(.system(size: 10, weight: .bold)).tracking(1.2).foregroundStyle(.white.opacity(0.8))
                    Text(savings, format: .currency(code: "USD")).font(.system(size: 35, weight: .bold, design: .rounded)).foregroundStyle(.white)
                    Text("Your savings account").font(.system(size: 12)).foregroundStyle(.white.opacity(0.8))
                }.padding(22).frame(maxWidth: .infinity, alignment: .leading).background(LinearGradient(colors:[violet, Color(red:0.55,green:0.38,blue:0.88)],startPoint:.topLeading,endPoint:.bottomTrailing),in:RoundedRectangle(cornerRadius:23))
                VStack(alignment: .leading, spacing: 14) {
                    HStack { Text("Savings goal").font(.system(size: 17, weight: .bold)); Spacer(); Image(systemName: "flag.fill").foregroundStyle(violet) }
                    Text(goalName).font(.system(size: 14, weight: .semibold))
                    ProgressView(value: min(savings / goalTarget, 1)).tint(violet).scaleEffect(x:1,y:1.5,anchor:.center)
                    HStack { Text(savings, format: .currency(code:"USD")); Spacer(); Text(goalTarget, format: .currency(code:"USD")) }.font(.system(size: 12, weight: .semibold)).foregroundStyle(.secondary)
                    Button("Move $100 into savings") {
                        guard balance >= 100 else { alertText = "Not enough in checking."; showAlert = true; return }
                        balance -= 100; savings += 100
                        transactions.insert(LedgerItem(title:"Savings deposit",subtitle:"Checking → Family Savings",amount:-100),at:0)
                        alertText = "$100 moved to Family Savings."; showAlert = true
                    }.font(.system(size: 14, weight: .bold)).foregroundStyle(violet).frame(maxWidth:.infinity).padding(14).background(lavender,in:RoundedRectangle(cornerRadius:13))
                }.padding(18).background(.white,in:RoundedRectangle(cornerRadius:20))
                Text("Savings and balances are sample values stored only while this demo is open.").font(.system(size:11)).foregroundStyle(.secondary)
            }.padding(.horizontal,20)
        }
    }

    private var activityView: some View {
        ScrollView {
            header
            VStack(alignment:.leading,spacing:16) {
                pageHeading("Activity",subtitle:"Your latest account movements.")
                VStack(spacing:0) {
                    ForEach(Array(transactions.enumerated()),id:\.element.id) { index,item in
                        transactionRow(item).padding(.horizontal,14)
                        if index != transactions.count - 1 { Divider().padding(.leading,70) }
                    }
                }.background(.white,in:RoundedRectangle(cornerRadius:20))
                if transactions.isEmpty { Text("No activity yet.").foregroundStyle(.secondary) }
            }.padding(.horizontal,20)
        }
    }

    private var tabBar: some View {
        HStack(spacing:0) {
            ForEach(MainTab.allCases,id:\.self) { item in
                Button { tab = item } label: {
                    VStack(spacing:5) {
                        Image(systemName:item.icon).font(.system(size:18,weight:.semibold))
                        Text(item.rawValue == "Buck Yourself" ? "Send" : item.rawValue).font(.system(size:9,weight:.semibold))
                    }.foregroundStyle(tab == item ? violet : .secondary).frame(maxWidth:.infinity).padding(.top,12).padding(.bottom,7)
                }
            }
        }.background(.white).overlay(alignment:.top){ Rectangle().fill(Color.black.opacity(0.06)).frame(height:1) }
    }

    private func quickAction(_ title:String,icon:String,tab target:MainTab)->some View {
        Button { tab = target } label: {
            VStack(spacing:8) { Image(systemName:icon).font(.system(size:17,weight:.semibold)).foregroundStyle(violet).frame(width:48,height:48).background(lavender,in:Circle()); Text(title).font(.system(size:10,weight:.semibold)).foregroundStyle(ink) }
        }.frame(maxWidth:.infinity)
    }
    private func accountTile(_ title:String,amount:Double,icon:String,tint:Color)->some View {
        VStack(alignment:.leading,spacing:12) {
            Image(systemName:icon).foregroundStyle(tint).frame(width:35,height:35).background(tint.opacity(0.12),in:RoundedRectangle(cornerRadius:10))
            Text(title).font(.system(size:11,weight:.semibold)).foregroundStyle(.secondary)
            Text(amount,format:.currency(code:"USD")).font(.system(size:17,weight:.bold,design:.rounded)).foregroundStyle(ink)
        }.frame(maxWidth:.infinity,alignment:.leading).padding(14).background(.white,in:RoundedRectangle(cornerRadius:17))
    }
    private func sectionTitle(_ title:String,action:String,target:MainTab = .activity)->some View {
        HStack { Text(title).font(.system(size:17,weight:.bold)).foregroundStyle(ink); Spacer(); Button(action){tab=target} }.font(.system(size:11,weight:.semibold)).foregroundStyle(violet)
    }
    private func pageHeading(_ title:String,subtitle:String)->some View {
        VStack(alignment:.leading,spacing:5) { Text(title).font(.system(size:27,weight:.bold,design:.rounded)).foregroundStyle(ink); Text(subtitle).font(.system(size:13)).foregroundStyle(.secondary) }
    }
    private func fieldLabel(_ value:String)->some View { Text(value).font(.system(size:10,weight:.bold)).tracking(1).foregroundStyle(.secondary) }
    private func transactionRow(_ item:LedgerItem)->some View {
        HStack(spacing:12) {
            Image(systemName:item.incoming ? "arrow.down.left" : "arrow.up.right").font(.system(size:13,weight:.bold)).foregroundStyle(item.incoming ? Color.green : violet).frame(width:39,height:39).background((item.incoming ? Color.green : violet).opacity(0.10),in:Circle())
            VStack(alignment:.leading,spacing:4) { Text(item.title).font(.system(size:13,weight:.semibold)).foregroundStyle(ink); Text(item.subtitle).font(.system(size:10)).foregroundStyle(.secondary) }
            Spacer()
            Text(item.amount,format:.currency(code:"USD")).font(.system(size:13,weight:.bold,design:.rounded)).foregroundStyle(item.incoming ? Color.green : ink)
        }.padding(.vertical,13)
    }
    private func sendMoney() {
        let amount = Double(transferAmount.replacingOccurrences(of:",",with:"")) ?? 0
        guard !recipient.trimmingCharacters(in:.whitespaces).isEmpty else { alertText = "Enter a recipient first."; showAlert = true; return }
        guard amount > 0 else { alertText = "Enter an amount greater than zero."; showAlert = true; return }
        guard amount <= balance else { alertText = "That is more than your available balance."; showAlert = true; return }
        balance -= amount
        transactions.insert(LedgerItem(title:"Sent to \(recipient)",subtitle:transferNote.isEmpty ? "BuckMe transfer • Just now" : transferNote,amount:-amount),at:0)
        recipient = ""; transferAmount = ""; transferNote = ""
        alertText = "Demo transfer complete. No real money was sent."
        showAlert = true
    }
}
