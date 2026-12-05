// Names for the vendors V deals with, so two "Food Vendors" are two people (James 19:27). A person's name comes only from
// their id, so nothing is saved and every save, old or new, gets the same names. Never reorder or resize these lists:
// the name is picked by index from the id, so any change renames everyone. For more names make a new pair of lists.
public abstract class RNVendorNames {
  public static func First(i: Int32) -> String {
    let a: array<String>;
    ArrayPush(a, "Hana");
    ArrayPush(a, "Mateo");
    ArrayPush(a, "Priya");
    ArrayPush(a, "Tomas");
    ArrayPush(a, "Leila");
    ArrayPush(a, "Dmitri");
    ArrayPush(a, "Amara");
    ArrayPush(a, "Kenji");
    ArrayPush(a, "Sofia");
    ArrayPush(a, "Rafael");
    ArrayPush(a, "Mei");
    ArrayPush(a, "Jamal");
    ArrayPush(a, "Ingrid");
    ArrayPush(a, "Carlos");
    ArrayPush(a, "Yara");
    ArrayPush(a, "Hiro");
    ArrayPush(a, "Nadia");
    ArrayPush(a, "Omar");
    ArrayPush(a, "Elena");
    ArrayPush(a, "Diego");
    ArrayPush(a, "Fatima");
    ArrayPush(a, "Lars");
    ArrayPush(a, "Chiara");
    ArrayPush(a, "Andre");
    ArrayPush(a, "Zoya");
    ArrayPush(a, "Mikael");
    ArrayPush(a, "Ines");
    ArrayPush(a, "Tariq");
    ArrayPush(a, "Noor");
    ArrayPush(a, "Pavel");
    ArrayPush(a, "Lucia");
    ArrayPush(a, "Ravi");
    ArrayPush(a, "Mina");
    ArrayPush(a, "Ivan");
    ArrayPush(a, "Alma");
    ArrayPush(a, "Sergio");
    ArrayPush(a, "Keiko");
    ArrayPush(a, "Dante");
    ArrayPush(a, "Selma");
    ArrayPush(a, "Bruno");
    ArrayPush(a, "Aiko");
    ArrayPush(a, "Felix");
    ArrayPush(a, "Rosa");
    ArrayPush(a, "Jin");
    ArrayPush(a, "Marta");
    ArrayPush(a, "Hector");
    ArrayPush(a, "Lena");
    ArrayPush(a, "Kofi");
    ArrayPush(a, "Paloma");
    ArrayPush(a, "Stefan");
    ArrayPush(a, "Dara");
    ArrayPush(a, "Yusuf");
    ArrayPush(a, "Greta");
    ArrayPush(a, "Nico");
    ArrayPush(a, "Amina");
    ArrayPush(a, "Viktor");
    ArrayPush(a, "Rin");
    ArrayPush(a, "Camila");
    ArrayPush(a, "Anders");
    ArrayPush(a, "Sana");
    ArrayPush(a, "Mario");
    return a[i];
  }

  public static func Last(i: Int32) -> String {
    let a: array<String>;
    ArrayPush(a, "Mori");
    ArrayPush(a, "Alvarez");
    ArrayPush(a, "Kowalski");
    ArrayPush(a, "Okafor");
    ArrayPush(a, "Nakamura");
    ArrayPush(a, "Silva");
    ArrayPush(a, "Petrov");
    ArrayPush(a, "Haddad");
    ArrayPush(a, "Lindqvist");
    ArrayPush(a, "Reyes");
    ArrayPush(a, "Tanaka");
    ArrayPush(a, "Moreau");
    ArrayPush(a, "Banerjee");
    ArrayPush(a, "Castillo");
    ArrayPush(a, "Ito");
    ArrayPush(a, "Novak");
    ArrayPush(a, "Mbeki");
    ArrayPush(a, "Rossi");
    ArrayPush(a, "Park");
    ArrayPush(a, "Duarte");
    ArrayPush(a, "Sokolov");
    ArrayPush(a, "Hassan");
    ArrayPush(a, "Weber");
    ArrayPush(a, "Ortega");
    ArrayPush(a, "Kimura");
    ArrayPush(a, "Dubois");
    ArrayPush(a, "Chen");
    ArrayPush(a, "Santos");
    ArrayPush(a, "Volkov");
    ArrayPush(a, "Ahmed");
    ArrayPush(a, "Larsen");
    ArrayPush(a, "Fujita");
    ArrayPush(a, "Mendes");
    ArrayPush(a, "Rahman");
    ArrayPush(a, "Costa");
    ArrayPush(a, "Yamada");
    ArrayPush(a, "Bauer");
    ArrayPush(a, "Navarro");
    ArrayPush(a, "Singh");
    ArrayPush(a, "Ferreira");
    ArrayPush(a, "Suzuki");
    ArrayPush(a, "Grant");
    ArrayPush(a, "Moreno");
    ArrayPush(a, "Okoye");
    ArrayPush(a, "Hayashi");
    ArrayPush(a, "Torres");
    ArrayPush(a, "Lund");
    ArrayPush(a, "Ali");
    ArrayPush(a, "Vega");
    ArrayPush(a, "Kato");
    ArrayPush(a, "Rivera");
    ArrayPush(a, "Nowak");
    ArrayPush(a, "Cohen");
    ArrayPush(a, "Diallo");
    ArrayPush(a, "Sato");
    ArrayPush(a, "Marin");
    ArrayPush(a, "Ruiz");
    ArrayPush(a, "Berg");
    ArrayPush(a, "Ochoa");
    ArrayPush(a, "Kang");
    ArrayPush(a, "Pereira");
    ArrayPush(a, "Dahl");
    return a[i];
  }

  // 61 and 62 have no common factor, so ids 0 to 3781 each get a different name.
  public static func Of(id: Int32) -> String {
    let k = (id * 1237) % 3782;
    if k < 0 {
      k += 3782;
    }
    return RNVendorNames.First(k % 61) + " " + RNVendorNames.Last(k % 62);
  }
}
