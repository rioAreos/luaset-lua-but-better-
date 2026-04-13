sysconfig.ERRtype("%selfexplain")

let nama: name = question("Siapa namamu?")
let umur: int = question("Berapa umurmu?")

if (umur >= 13 & nama == "Rio") {
  print("Halo Developer Luaset!")
}

if (umur < 13 ?? nama == "Tamu") {
  print("Akses Neutral diberikan untuk ${nama}")
}
