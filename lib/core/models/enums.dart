// Ajan 0 — dondurulmuş sözleşme.
// Enum adları (name) kayıt dosyasında ve balance.json anahtarlarında kullanılır;
// yeniden adlandırmak kayıt bozar.

enum VehicleType {
  truck,
  tir,
  excavator20,
  excavator30,
  excavator50,
  loader,
  dozer,
}

enum StaffRole { driver, operator }

enum ManagerType { siteChief, accountant, tenderExpert, logisticsChief }

enum BotPersonality { cautious, stubborn, bluffer }

/// active: kazı sürüyor · finished: hacim tamam, hakediş bekliyor · paid: kapandı.
enum JobStatus { active, finished, paid }

/// İhale kâr göstergesi rengi.
enum ProfitLevel { profit, breakEven, loss }

/// Alt simge menüsündeki 5 sekme, soldan sağa.
enum ShellTab { dashboard, tenders, sites, projects, fleet, workforce, company }

/// Zemin türü (Aşama 6). balance.json → soil anahtarları.
enum SoilType { soft, clay, rock }

/// İşveren türü (Aşama 6).
enum ClientType { contractor, individual, cooperative }
