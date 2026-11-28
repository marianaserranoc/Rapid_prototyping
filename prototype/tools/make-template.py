"""Builds web/daba-modele-cours.xlsx, the schedule template owners download (R13). Run: python3 tools/make-template.py"""
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.worksheet.datavalidation import DataValidation

wb = Workbook(); ws = wb.active; ws.title = "Cours"
heads = ["Date", "Heure", "Cours", "Catégorie", "Coach", "Prix (MAD)", "Places", "Durée (min)", "Sur la carte"]
widths = [14, 10, 26, 16, 16, 12, 10, 13, 14]
blue = PatternFill("solid", fgColor="3540C8"); line = Side(style="thin", color="D9DCEB")
for i, (h, w) in enumerate(zip(heads, widths), 1):
    c = ws.cell(row=1, column=i, value=h); c.font = Font(bold=True, color="FFFFFF"); c.fill = blue
    c.alignment = Alignment(vertical="center"); ws.column_dimensions[c.column_letter].width = w
ws.row_dimensions[1].height = 24; ws.freeze_panes = "A2"
for r in range(2, 202):
    ws.cell(row=r, column=1).number_format = "DD/MM/YYYY"
    ws.cell(row=r, column=2).number_format = "HH:MM"
    for col in range(1, 10): ws.cell(row=r, column=col).border = Border(bottom=line)
cats = DataValidation(type="list", formula1='"reformer,pilates,yoga,barre,boxing,hyrox,dance,other"', allow_blank=True)
yesno = DataValidation(type="list", formula1='"oui,non"', allow_blank=True)
price = DataValidation(type="decimal", operator="between", formula1="1", formula2="5000", allow_blank=True)
seats = DataValidation(type="whole", operator="between", formula1="1", formula2="50", allow_blank=True)
dur = DataValidation(type="whole", operator="between", formula1="15", formula2="240", allow_blank=True)
for dv, rng in [(cats, "D2:D201"), (yesno, "I2:I201"), (price, "F2:F201"), (seats, "G2:G201"), (dur, "H2:H201")]:
    dv.error = "Valeur non valide / invalid value"; ws.add_data_validation(dv); dv.add(rng)

help_ = wb.create_sheet("Aide - Help")
lines = [
 ("Comment remplir / How to fill in", True),
 ("1. Une ligne par cours, dans l'onglet « Cours ». / One row per class, in the “Cours” tab.", False),
 ("2. Date au format JJ/MM/AAAA, heure au format HH:MM (heure du Maroc). / Date DD/MM/YYYY, time HH:MM (Morocco time).", False),
 ("3. Prix = votre prix normal, en MAD. Daba ne fait jamais de remise. / Price = your normal price in MAD. Daba never discounts.", False),
 ("4. Places = nombre de places que vous ouvrez (1 à 50). / Seats = how many seats you open (1–50).", False),
 ("5. Durée en minutes (vide = 50). « Sur la carte » : oui ou non (vide = oui).", False),
 ("6. Catégories : reformer, pilates, yoga, barre, boxing, hyrox, dance, other.", False),
 ("7. Importez le fichier dans l'Espace studio → Cours → Importer. Rien n'est enregistré tant qu'une ligne a une erreur.", False),
 ("   Import it in Studio space → Classes → Import. Nothing is saved while any row has an error.", False),
 ("", False), ("Exemples (ne pas copier les dates passées) / Examples", True),
]
for i, (txt, bold) in enumerate(lines, 1):
    c = help_.cell(row=i, column=1, value=txt); c.font = Font(bold=bold, size=12 if bold else 11)
ex = [heads, ["02/12/2026", "11:00", "Reformer Pilates", "reformer", "Salma", 300, 2, 50, "oui"],
      ["03/12/2026", "18:30", "Vinyasa Yoga", "yoga", "Nora", 180, 4, 60, "non"]]
for r, row in enumerate(ex, len(lines) + 1):
    for col, v in enumerate(row, 1):
        c = help_.cell(row=r, column=col, value=v); c.font = Font(bold=(r == len(lines) + 1), italic=(r > len(lines) + 1), color="5B5F80" if r > len(lines) + 1 else "14163A")
help_.column_dimensions["A"].width = 16
wb.save("web/daba-modele-cours.xlsx"); print("ok")
