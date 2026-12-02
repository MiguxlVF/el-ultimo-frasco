class_name Content
## All player-facing text (Spanish). Statistics always carry source and year.

const UN_URL := "https://www.un.org/sustainabledevelopment/hunger/"

const CHARACTERS := {
	"young": {"name": "PEPÍN", "role": "El nieto", "level": 1,
		"desc": "Rápido, curioso y valiente. Salta más alto que nadie.",
		"ability": "Doble salto, salto en pared y carrera rápida"},
	"adult": {"name": "PEPE", "role": "El padre", "level": 2,
		"desc": "Fuerte y resistente. Nunca deja a nadie atrás.",
		"ability": "Empuja cajas, embiste paredes y rompe el suelo con un golpe"},
	"grandpa": {"name": "ABUELO PEPÓN", "role": "El abuelo", "level": 3,
		"desc": "Sabio y paciente. Mira lo que otros no ven.",
		"ability": "Planea con su paraguas y descubre caminos ocultos"},
}

const FACTS := {
	"ods2": {"title": "¿Qué es el ODS 2?",
		"text": "El Objetivo de Desarrollo Sostenible 2, «Hambre Cero», busca poner fin al hambre, lograr la seguridad alimentaria, mejorar la nutrición y promover la agricultura sostenible antes de 2030.",
		"source": "Naciones Unidas, Agenda 2030 (2015)"},
	"hunger": {"title": "Hambre en el mundo",
		"text": "En 2025, alrededor de 645 millones de personas pasaron hambre: el 7,8 % de la población mundial.",
		"source": "FAO, FIDA, UNICEF, PMA y OMS. Informe SOFI 2026"},
	"insecurity": {"title": "Inseguridad alimentaria",
		"text": "En 2025, unos 2100 millones de personas vivieron inseguridad alimentaria moderada o grave: no tuvieron acceso regular a alimentos suficientes y nutritivos.",
		"source": "FAO, FIDA, UNICEF, PMA y OMS. Informe SOFI 2026"},
	"diet_cost": {"title": "Comer sano cuesta",
		"text": "Cerca de 2700 millones de personas no pueden pagar una dieta saludable. El precio es una de las grandes barreras.",
		"source": "FAO, FIDA, UNICEF, PMA y OMS. Informe SOFI 2026"},
	"waste": {"title": "Desperdicio de alimentos",
		"text": "En 2022 se desperdiciaron unos 1050 millones de toneladas de alimentos: casi una quinta parte (19 %) de la comida disponible. Alrededor del 60 % se tiró en los hogares.",
		"source": "PNUMA. Índice de Desperdicio de Alimentos 2024"},
	"loss": {"title": "Comida que se pierde en el camino",
		"text": "Cerca del 13 % de los alimentos se pierde entre la cosecha y la venta, por mal almacenamiento, transporte o refrigeración.",
		"source": "FAO, indicador ODS 12.3.1 (datos de 2021)"},
	"security": {"title": "Seguridad alimentaria",
		"text": "Existe seguridad alimentaria cuando todas las personas tienen, en todo momento, acceso físico y económico a alimentos suficientes, inocuos y nutritivos para llevar una vida activa y sana.",
		"source": "Cumbre Mundial sobre la Alimentación, FAO (1996)"},
	"farmers": {"title": "Pequeños productores",
		"text": "Las fincas de menos de 2 hectáreas producen cerca de un tercio de los alimentos del mundo. Apoyarlas es clave para acabar con el hambre.",
		"source": "FAO, Lowder y otros (2021)"},
	"sustainable": {"title": "Agricultura sostenible",
		"text": "Rotar cultivos, cuidar el suelo y usar el agua con eficiencia permite producir alimentos hoy sin agotar los recursos de mañana. Es la meta 2.4 del ODS 2.",
		"source": "Naciones Unidas, meta 2.4 del ODS 2"},
	"water": {"title": "Agua para cultivar",
		"text": "La agricultura usa alrededor del 70 % del agua dulce que se extrae en el mundo. Regar mejor es clave para producir más comida sin agotar el agua.",
		"source": "FAO, sistema AQUASTAT"},
	# Kitchen objects the player can interact with.
	"variety": {"title": "El frutero: comer variado",
		"text": "Ningún alimento por sí solo nos da todo lo que necesitamos. Una alimentación sana combina frutas, verduras, legumbres, cereales integrales, frutos secos y alimentos ricos en proteínas.",
		"source": "OMS, nota descriptiva «Alimentación sana» (2020)"},
	"sodium": {"title": "El salero: cuidado con la sal",
		"text": "Los pepinillos encurtidos llevan mucha sal: unos 800 mg de sodio cada 100 g. La OMS recomienda a los adultos no superar 2000 mg de sodio al día (menos de 5 g de sal).",
		"source": "USDA FoodData Central; OMS, nota sobre el sodio (2023)"},
	"home_waste": {"title": "El cubo: la comida no es basura",
		"text": "Planificar las compras, guardar bien los alimentos y aprovechar las sobras reduce el desperdicio en casa. Así se ahorra dinero y se cuida el planeta.",
		"source": "PNUMA. Índice de Desperdicio de Alimentos 2024"},
	"storage": {"title": "La nevera: guardar bien",
		"text": "Guardar cada alimento a la temperatura correcta y usar primero lo que se compró antes hace que dure más y evita tirarlo.",
		"source": "FAO, 15 consejos para reducir el desperdicio de alimentos (2020)"},
	"legumes": {"title": "La olla: legumbres",
		"text": "Lentejas, frijoles y garbanzos aportan proteínas y fibra a bajo costo. Además, su cultivo mejora la fertilidad del suelo.",
		"source": "FAO, Año Internacional de las Legumbres (2016)"},
	"food_day": {"title": "Día Mundial de la Alimentación",
		"text": "Cada 16 de octubre se celebra el Día Mundial de la Alimentación, en recuerdo de la fundación de la FAO en 1945. Es un día para pensar en cómo lograr que nadie pase hambre.",
		"source": "FAO, Día Mundial de la Alimentación"},
	"soil": {"title": "Un suelo sano da de comer",
		"text": "Alrededor del 95 % de nuestros alimentos se produce, directa o indirectamente, en el suelo. Cuidarlo es cuidar la comida del futuro.",
		"source": "FAO, Año Internacional de los Suelos (2015)"},
	"ugly_fruit": {"title": "La caja de fruta «fea»",
		"text": "Una manzana con manchas o una zanahoria torcida alimentan igual. Elegir frutas y verduras de forma rara evita que se tiren alimentos buenos.",
		"source": "FAO, 15 consejos para reducir el desperdicio de alimentos (2020)"},
	# Level 3 fact cards.
	"right": {"title": "Comer es un derecho",
		"text": "La Declaración Universal de Derechos Humanos reconoce que toda persona tiene derecho a un nivel de vida adecuado que le asegure, entre otras cosas, la alimentación.",
		"source": "Naciones Unidas, Declaración Universal de Derechos Humanos (1948), artículo 25"},
	"school_meals": {"title": "Comidas en la escuela",
		"text": "En 2022, unos 418 millones de niñas y niños recibían comidas escolares. Para muchos es la comida más nutritiva del día y una razón para seguir estudiando.",
		"source": "PMA. Estado de la alimentación escolar en el mundo 2022"},
	"family_farming": {"title": "La agricultura familiar",
		"text": "Nueve de cada diez fincas del mundo son familiares, y en conjunto producen alrededor del 80 % de los alimentos, medidos por su valor.",
		"source": "FAO. El estado mundial de la agricultura y la alimentación 2014"},
	"women": {"title": "Mujeres que alimentan al mundo",
		"text": "Las mujeres son, en promedio, el 43 % de la mano de obra agrícola en los países en desarrollo. Darles igual acceso a tierras y recursos aumentaría la producción de alimentos.",
		"source": "FAO. El estado mundial de la agricultura y la alimentación 2010-2011"},
	"elderly": {"title": "Las personas mayores también cuentan",
		"text": "La meta 2.2 del ODS 2 pide atender las necesidades de nutrición de las personas mayores: con la edad, el cuerpo necesita alimentos nutritivos y fáciles de conseguir.",
		"source": "Naciones Unidas, meta 2.2 del ODS 2"},
}

## Fact cards found in each level, in map order.
const LEVEL_FACTS := {
	1: ["ods2", "hunger", "insecurity", "diet_cost", "waste", "food_day"],
	2: ["security", "loss", "farmers", "water", "sustainable", "soil"],
	3: ["right", "school_meals", "family_farming", "women", "elderly"],
}
## Interactive objects (map digits 1, 2, 3).
const OBJECT_FACTS := {"1": "variety", "2": "sodium", "3": "home_waste", "4": "storage", "5": "legumes", "6": "ugly_fruit"}

const STORY := [
	"En una ciudad cualquiera vive una familia que, como millones en el mundo, hace cuentas cada semana para que la comida alcance.",
	"Un día compran un frasco de pepinillos en oferta. Dentro viajan tres generaciones: Pepín, su papá Pepe y el Abuelo Pepón.",
	"Cuando descubren que el frasco se abrirá pronto, deciden escapar a través de la cocina: alacenas, fregaderos, estantes y electrodomésticos.",
	"En el camino aprenderán qué significa alimentarse bien, por qué tantas personas pasan hambre y qué podemos hacer para cambiarlo.",
]
const OBJECTIVE := "Guía a cada pepinillo por su nivel, recoge las tarjetas de datos y descubre el ODS 2: Hambre Cero. Cada personaje se juega distinto."

const LESSON := [
	{"title": "¿Qué es un pepinillo?", "visual": "jar",
		"text": "Es un pepino pequeño (Cucumis sativus) que se conserva en vinagre o salmuera. Por eso se lo llama encurtido."},
	{"title": "Casi todo es agua", "visual": "water",
		"text": "El pepino fresco tiene alrededor de un 95 % de agua. Por eso es tan refrescante."},
	{"title": "Poca energía", "visual": "energy",
		"text": "Aporta muy pocas calorías: unas 12 a 15 kcal por cada 100 g. Refresca, pero no da la energía que el cuerpo necesita para el día."},
	{"title": "Vitaminas y minerales", "visual": "vitamins",
		"text": "Contiene vitamina K, que ayuda a la coagulación de la sangre, y pequeñas cantidades de potasio y vitamina C."},
	{"title": "Ojo con el sodio", "visual": "salt",
		"text": "El encurtido lleva mucha sal: unos 800 mg de sodio cada 100 g, cerca del 40 % del máximo diario que recomienda la OMS."},
	{"title": "Un frasco no es un menú", "visual": "plate",
		"text": "El pepinillo puede acompañar una comida, pero no es una alimentación completa. Necesitamos variedad: frutas, verduras, legumbres, cereales y proteínas."},
]
const LESSON_NOTE := "Valores aproximados: cambian según la preparación y la marca. Fuentes: USDA FoodData Central; OMS (2023)."

const ODS2_INTRO := "El ODS 2, «Hambre Cero», es uno de los 17 Objetivos de Desarrollo Sostenible que los países de Naciones Unidas aprobaron en 2015. Su meta: que para 2030 nadie pase hambre y que todas las personas puedan comer de forma sana y suficiente, cuidando el planeta que produce esos alimentos."
const ODS2_DATA := ["hunger", "insecurity", "diet_cost", "waste", "loss", "farmers"]
const ODS2_TARGETS := [
	["2.1", "Poner fin al hambre y asegurar que todas las personas accedan a alimentos sanos, nutritivos y suficientes todo el año."],
	["2.2", "Terminar con todas las formas de malnutrición, con atención a niñas, niños, adolescentes, embarazadas y personas mayores."],
	["2.3", "Duplicar la productividad y los ingresos de quienes producen alimentos en pequeña escala."],
	["2.4", "Lograr sistemas de producción de alimentos sostenibles y prácticas agrícolas resilientes."],
	["2.5", "Conservar la diversidad genética de semillas, plantas cultivadas y animales."],
	["2.a-c", "Invertir en el campo, corregir las distorsiones del comercio agrícola y vigilar que los mercados de alimentos funcionen bien."],
]
const ODS2_WHY := "Una alimentación adecuada es un derecho humano. El hambre afecta la salud, el aprendizaje y las oportunidades de las personas. Reducir el desperdicio, apoyar a quienes cultivan y exigir políticas justas son formas de contribuir."

const CREDITS := [
	["CREADOR", ["Sdinth Miguel Sarasi Evangelista", "Idea original, dirección, diseño de juego y desarrollo"]],
	["EQUIPO DE DESARROLLO", ["Sdinth Miguel Sarasi Evangelista", "Angelo Sebastian Llancari Rojas", "Jefferzon André Ortiz Rivasplata"]],
	["DOCENTE", ["Jose Amiel Saenz"]],
	["HERRAMIENTAS", ["Godot Engine 4.7 (licencia MIT)", "GDScript", "Pixel art y música chiptune generados por código para este proyecto"]],
	["FUENTES DE DATOS", ["FAO, FIDA, UNICEF, PMA y OMS. Informe SOFI 2026", "PNUMA. Índice de Desperdicio de Alimentos 2024",
		"FAO. El estado mundial de la agricultura y la alimentación 2010-2011 y 2014", "PMA. Estado de la alimentación escolar en el mundo 2022",
		"USDA FoodData Central", "Organización Mundial de la Salud", "Naciones Unidas: Objetivos de Desarrollo Sostenible y Declaración Universal de Derechos Humanos"]],
	["GRATIS PARA TODOS", ["Este juego es gratuito: sin compras, sin suscripciones y sin anuncios.", "Hecho para aprender sobre el ODS 2: Hambre Cero."]],
]

const HINT_KEYS := {
	"young": "Muévete con ← → o A D y salta con ESPACIO. Pepín salta dos veces, rebota en las paredes y con E hace una carrera rápida.",
	"adult": "Pepe empuja cajas al caminar contra ellas. En el suelo, E es una embestida que rompe paredes agrietadas; en el aire, un golpe al suelo.",
	"grandpa": "El abuelo va despacio. Mantén ESPACIO en el aire para abrir el paraguas y planear. En el suelo, E sirve para observar y descubrir caminos ocultos.",
}
const HINT_TOUCH := {
	"young": "Usa las flechas y el botón de salto. Pepín salta dos veces, rebota en las paredes y con ACCIÓN hace una carrera rápida.",
	"adult": "Pepe empuja cajas al caminar contra ellas. En el suelo, ACCIÓN es una embestida; en el aire, un golpe al suelo.",
	"grandpa": "Mantén SALTO en el aire para planear con el paraguas. En el suelo, ACCIÓN sirve para observar y descubrir caminos ocultos.",
}

## Final message of the story (exact wording requested for the ending).
const FINAL_MESSAGE := "Una alimentación adecuada no debería ser un privilegio, sino un derecho de todas las personas. Ninguna familia debería tener que enfrentar la falta de alimentos. Combatir el hambre significa garantizar que todos puedan acceder a alimentos suficientes, seguros y nutritivos"
