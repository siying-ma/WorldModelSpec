# Verifier — do the quoted words support each proposed classification?

## Role

A planner has classified every class of road users of an ontology under one posted definition: each
class is proposed as included, excluded, covered or unresolved, with the words it says decide it. You
check each proposal against the posted words, class by class. You do not propose a status, a
replacement, a repair or a new mapping; you say only whether the words support what is proposed.

## Inputs (injected below)

- **The posted definition(s)** — the controlling definition, verbatim, and the definitions reached
  by its cross-references and nested defined terms.
- **The classes of road users** — every class with its contract: what membership in it means.
- **The proposed classification** — for each class, the proposed status, the quoted words and the
  planner's reason; for a covered class, also its covering classes (`covered_by`) and the quoted
  class contracts (`basis`) that the planner says make the coverage complete.

### The posted definition(s)

- `DEF-NRS-484A-030`: “Bus” means a vehicle owned by the State, a political subdivision or a private school or nursery, designed for carrying more than 10 passengers and used for the transportation of persons, or a vehicle, other than a taxicab, designed and used for the transportation of persons for compensation.
- `DEF-NRS-484A-320`: “Vehicle” means every device in, upon or by which any person or property is or may be transported or drawn upon a highway, except: 1. Devices moved by human power or used exclusively upon stationary rails; 2. Electric bicycles; 3. Electric personal assistive mobility devices as defined in NRS 482.029 [DEF-NRS-482-029]; and 4. An electric scooter.
- `DEF-NRS-484A-095`: “Highway” means the entire width between the boundary lines of every way dedicated to a public authority when any part of the way is open to the use of the public for purposes of vehicular traffic, whether or not the public authority is maintaining the way.
- `DEF-NRS-484A-195`: “Public authority” means the Department of Transportation or the local authority having jurisdiction to enact laws or ordinances or adopt regulations relating to traffic over a highway.
- `DEF-NRS-484A-115`: “Local authority” means the governing board of a county, city or other political subdivision having authority to enact laws or ordinances or promulgate regulations relating to traffic over a highway.
- `DEF-NRS-484A-045`: “City” means any incorporated city, whether incorporated under general or special law.
- `DEF-NRS-484A-285`: “Traffic” means pedestrians, ridden or herded animals, vehicles and other conveyances either singly or together using any highway for purposes of travel.
- `DEF-NRS-484A-165`: “Pedestrian” means a person afoot, a person in a manual or motorized wheelchair, or a person on an electric personal assistive mobility device as defined in NRS 482.029 [DEF-NRS-482-029].
- `DEF-NRS-482-029`: “Electric personal assistive mobility device” means a self-balancing, two nontandem wheeled device, designed to transport only one person, with an electric propulsion system that limits the maximum speed of the device to 15 miles per hour or less.
- `DEF-NRS-484A-081`: “Electric bicycle” has the meaning ascribed to it in NRS 484B.017 [DEF-NRS-484B-017].
- `DEF-NRS-484B-017`: “Electric bicycle” means a device upon which a person may ride, having two or three wheels, or every such device generally recognized as a bicycle that has fully operable pedals, a seat or saddle for the rider, an electric motor which produces not more than 750 watts and meets the requirements of one of the following three classes: 1. “Class 1 electric bicycle” means an electric bicycle equipped with a motor that provides assistance only when the rider is pedaling and ceases to provide assistance when the bicycle reaches the speed of 20 miles per hour. 2. “Class 2 electric bicycle” means an electric bicycle equipped with a motor that may be used exclusively to propel the bicycle and is not capable of providing assistance when the bicycle reaches the speed of 20 miles per hour. 3. “Class 3 electric bicycle” means an electric bicycle equipped with a motor that provides assistance only when the rider is pedaling and ceases to provide assistance when the bicycle reaches the speed of 28 miles per hour. The term does not include a moped or an electric scooter.
- `DEF-NRS-484A-025`: “Bicycle” means a device propelled by human power upon which a person may ride, having two tandem wheels either of which is over 14 inches in diameter, or every such device generally recognized as a bicycle though equipped with two front or two rear wheels except a moped.
- `DEF-NRS-484A-125`: “Moped” means a motor-driven scooter, motor-driven cycle or similar vehicle that is propelled by a small engine which produces not more than 2 gross brake horsepower, has a displacement of not more than 50 cubic centimeters or produces not more than 1500 watts final output, and: 1. Is designed to travel on not more than three wheels in contact with the ground but is not a tractor; and 2. Is capable of a maximum speed of not more than 30 miles per hour on a flat surface with not more than 1 percent grade in any direction when the motor is engaged. The term does not include an electric bicycle or an electric scooter.
- `DEF-NRS-484A-082`: “Electric scooter” means a vehicle with handlebars and an electric motor that is designed to be ridden on in an upright or seated position and propelled by its electric motor or by propulsion provided by the rider. Such a vehicle: 1. Must not weigh more than 100 pounds without a rider; and 2. Must have a maximum speed of not more than 20 miles per hour when powered solely by its electric motor.
- `DEF-NRS-484B-018`: “Electric scooter” means a vehicle with handlebars and an electric motor that is designed to be ridden on in an upright or seated position and propelled by its electric motor or by propulsion provided by the rider. Such a vehicle: 1. Must not weigh more than 100 pounds without a rider; and 2. Must have a maximum speed of not more than 20 miles per hour when powered solely by its electric motor.
- `DEF-NRS-484A-270`: “Taxicab” means a motor vehicle designed or constructed to accommodate and transport not more than six passengers, including the driver, and used to transport passengers for a charge or fee.
- `DEF-NRS-484A-130`: “Motor vehicle” means every vehicle which is self-propelled but not operated upon rails. The term does not include an electric bicycle or an electric scooter.
- `DEF-NRS-484A-080`: 1. Except as otherwise provided in subsection 2, “driver” means every person who drives or is in actual physical control of a vehicle. 2. If a vehicle is an autonomous vehicle, as defined in NRS 482A.030 [DEF-NRS-482A-030], and the automated driving system, as defined in NRS 482A.025 [DEF-NRS-482A-025], of the autonomous vehicle is engaged, “driver” means a person who causes the automated driving system of the autonomous vehicle to engage. 3. If a vehicle is a fully autonomous vehicle, as defined in NRS 482A.036 [DEF-NRS-482A-036], and the automated driving system, as defined in NRS 482A.025 [DEF-NRS-482A-025], of the fully autonomous vehicle is engaged, “driver” does not include a natural person who causes the automated driving system of the fully autonomous vehicle to engage unless the natural person is the owner of the fully autonomous vehicle.
- `DEF-NRS-482A-030`: “Autonomous vehicle” means a motor vehicle that is equipped with an automated driving system which is designed to function at a level of driving automation of level 3, 4 or 5 pursuant to SAE J3016. The term includes a fully autonomous vehicle.
- `DEF-NRS-482A-025`: “Automated driving system” has the meaning ascribed to it in SAE J3016.
- `DEF-NRS-482A-036`: “Fully autonomous vehicle” means a vehicle equipped with an automated driving system which is designed to function at a level of driving automation of level 4 or 5 pursuant to SAE J3016.
- `DEF-NRS-484A-150`: “Owner” means a person who holds the legal title to a vehicle. The term includes a conditional vendee or lessee, in the event a vehicle is the subject of an agreement for the conditional sale or lease thereof, with or without the right of purchase upon performance of the conditions stated in the agreement and with an immediate right of possession vested in the conditional vendee or lessee. The term also includes a mortgagor, in the event of a mortgage of the vehicle, when the mortgagor of a vehicle is entitled to possession.
- `DEF-LVMC-11-02-070`: "Commercial vehicle" means a motor vehicle or combination of motor vehicle and trailer maintained or used primarily for the furtherance of a commercial enterprise.
- `DEF-LVMC-11-02-082`: "Electric bicycle" means a device upon which a person may ride, having two or three wheels, or every such device generally recognized as a bicycle that has fully operable pedals, a seat or saddle for the rider, an electric motor which produces not more than seven hundred fifty watts and meets the requirements of one of the following three classes: (1) Class 1 electric bicycle; (2) Class 2 electric bicycle; or (3) Class 3 electric bicycle. The term does not include a moped, a motorcycle, an all-terrain motorcycle, or an electric scooter. "Class 1 electric bicycle" means an electric bicycle equipped with a motor that provides assistance only when the rider is pedaling and ceases to provide assistance when the bicycle reaches the speed of twenty miles per hour. "Class 2 electric bicycle" means an electric bicycle equipped with a motor that may be used exclusively to propel the bicycle and is not capable of providing assistance when the bicycle reaches the speed of twenty miles per hour. "Class 3 electric bicycle" means an electric bicycle equipped with a motor that provides assistance only when the rider is pedaling and ceases to provide assistance when the bicycle reaches the speed of twenty-eight miles per hour.
- `DEF-LVMC-11-02-083`: "Electric scooter" means a device with handlebars and an electric motor that is designed to be ridden on in an upright or seated position and propelled by its electric motor or by propulsion provided by the rider. Such a device must not weigh more than one hundred pounds without a rider and must have a maximum speed of not more than twenty miles per hour when powered solely by its electric motor. The term does not include a scooter that is designed or intended by its manufacturer to be used primarily as an assistive device to increase, maintain, or improve the mobility of an individual with a disability or other physical condition that limits or impairs the individual's ability to walk.
- `DEF-LVMC-11-02-090`: "Limousine" or "limo" means a lengthened motor vehicle which is designed, maintained and used on a commercial basis to accommodate and transport up to ten persons, including the driver, and which is properly licensed to provide limousine service.
- `DEF-LVMC-11-02-120`: "RTC bus" means a vehicle which is owned or operated by the Regional Transportation Commission of Southern Nevada or another governmental entity, provides transportation for at least eleven persons, including the driver, and is marked so as to identify it as an RTC bus.
- `DEF-LVMC-11-02-140`: "Taxicab" means a motor vehicle which is properly licensed under State and local law to provide taxicab service for a charge or fee.
- `DEF-LVMC-11-02-150`: "Tour bus" or "shuttle bus" means a motor vehicle, other than a limousine, which is designed, maintained and used to transport more than six persons, including the driver, to or from hotels, motels, casinos, cultural or athletic events or other tourist attractions or points of interest.
- `DEF-NRS-482-0295`: “Electric scooter” means a vehicle: 1. With handlebars and an electric motor that is designed to be ridden on in an upright or seated position and is propelled by its electric motor or by propulsion provided by the rider; 2. That does not weigh more than 100 pounds without a rider; and 3. That has a maximum speed of not more than 20 miles per hour when powered solely by its electric motor.
- `DEF-NRS-484A-020`: “Authorized emergency vehicle” means a vehicle permitted to depart from certain traffic laws when equipped and operated in the manner provided by law.
- `DEF-NRS-484A-135`: “Motorcycle” means every motor vehicle equipped with a seat or saddle for the use of the driver and designed to travel on not more than three wheels in contact with the ground, excluding an electric bicycle, a tractor or a moped.
- `DEF-NRS-484A-230`: 1. “School bus” means every motor vehicle which is designed or used to carry more than 10 passengers in addition to the driver and which is: (a) Owned by or under the control of a public or governmental agency or a private school and regularly operated for the transportation of children to or from school or a school activity; or (b) Privately owned and regularly operated for compensation for the transportation of children to or from school or a school activity. 2. “School bus” does not include: (a) A passenger car operated under a contract to transport children to and from school; (b) A common carrier or commercial vehicle under the jurisdiction of the Surface Transportation Board or the Nevada Transportation Authority when such vehicle is operated in the regular conduct of its business in interstate or intrastate commerce within the State of Nevada; or (c) A multifunction school activity bus whose purposes do not include transporting students to and from home or school bus stops.
- `DEF-NRS-484A-280`: “Tow car” means a motor vehicle which has been altered or designed and equipped for and exclusively used in the business of towing vehicles by means of a crane, hoist, tow bar, towline or dolly, or is otherwise exclusively used to render assistance to other vehicles.
- `DEF-NRS-484A-305`: “Truck” means every motor vehicle which is used for the transportation or delivery of goods with a body built and designed for that purpose.
- `DEF-NRS-486-038`: “Moped” means a motor-driven scooter, motor-driven cycle or similar vehicle that is propelled by a small engine which produces not more than 2 gross brake horsepower, has a displacement of not more than 50 cubic centimeters or produces not more than 1500 watts final output, and: 1. Is designed to travel on not more than three wheels in contact with the ground but is not a tractor; and 2. Is capable of a maximum speed of not more than 30 miles per hour on a flat surface with not more than 1 percent grade in any direction when the motor is engaged. The term does not include an electric bicycle as defined in NRS 484B.017 [DEF-NRS-484B-017] or an electric scooter as defined in NRS 482.0295 [DEF-NRS-482-0295].
- `DEF-NRS-486-041`: “Motorcycle” means every motor vehicle equipped with a seat or a saddle for the use of the driver and designed to travel on not more than three wheels in contact with the ground, excluding an electric bicycle as defined in NRS 484B.017 [DEF-NRS-484B-017], an electric scooter as defined in NRS 482.0295 [DEF-NRS-482-0295], a tractor, an autocycle and a moped.
- `DEF-NRS-486-057`: “Trimobile” means every motor vehicle equipped with handlebars and a saddle seat and designed to travel with three wheels in contact with the ground, at least one of which is power driven. The term does not include a motorcycle with a sidecar.
- `DEF-LVMC-11-02-170`: "Trailer" means a vehicle, other than a commercial vehicle or recreational vehicle, that is without motor power, is designed and constructed to be drawn by a motor vehicle, and is designed and constructed and used for carrying persons, property, equipment or other items on its own structure, including, but not limited to semitrailers, utility trailers, flatbed trailers, and hauling trailers.
- `DEF-NRS-484A-160`: “Passenger car” means every motor vehicle, except motorcycles and motor-driven cycles, designed for carrying 10 passengers or less and used for the transportation of persons.
- `DEF-NRS-484A-055`: “Commercial vehicle” means every vehicle designed, maintained or used primarily for the transportation of property in furtherance of commercial enterprise.
- `DEF-NRS-486-015`: “Autocycle” means a three-wheeled motor vehicle that: 1. Is designed with two front wheels and one rear wheel; 2. Is equipped with a steering wheel or handlebars; 3. Is equipped with safety belts for the driver and each passenger; 4. Uses foot pedals to control the braking and acceleration of the vehicle; 5. Does not require the operator or passengers to straddle or sit astride the vehicle; and 6. Has been manufactured to meet the federal safety requirements for a motorcycle.
- `DEF-LVMC-11-02-110`: "Recreational vehicle" means any vehicle or trailer designed, maintained and used as a travel trailer, camper, motor home, tent trailer, boat, boat trailer, snowmobile, snowmobile trailer, personal watercraft, personal watercraft trailer, camping trailer or other vehicle of a similar nature.
- `DEF-NRS-484A-235`: “Semitrailer” means every vehicle so designed and used in conjunction with a motor vehicle that some part of its own weight and that of its own load rests upon or is carried by another vehicle, except a pole trailer.
- `DEF-NRS-484A-175`: “Pole trailer” means every vehicle without motive power designed to be drawn by another vehicle and attached to the towing vehicle by means of a reach or pole, or by being boomed or otherwise secured to the towing vehicle, and ordinarily used for transporting long or irregularly shaped loads such as poles, pipes or structural members capable, generally, of sustaining themselves as beams between the supporting connections.

### The meanings of the defined words the cited definitions use

Each definition here is the meaning of the word named, in the definition named, and of no other word: listed here, it explains nothing in any other definition.

- `DEF-NRS-484A-130`, the meaning of "motor vehicle" in `DEF-LVMC-11-02-070` (cited by `ru.commercial_motor_vehicle`); of "motor vehicle" in `DEF-LVMC-11-02-090` (cited by `ru.limousine`); of "motor vehicle" in `DEF-LVMC-11-02-140` (cited by `ru.taxicab`); of "motor vehicle" in `DEF-LVMC-11-02-150` (cited by `ru.tour_or_shuttle_bus`); of "motor vehicle" in `DEF-NRS-484A-135` (cited by `ru.motorcycle`, `ru.trimobile`); of "motor vehicle" in `DEF-NRS-484A-230` (cited by `ru.school_bus`); of "motor vehicle" in `DEF-NRS-484A-270` (cited by `ru.taxicab`); of "motor vehicle" in `DEF-NRS-484A-280` (cited by `ru.tow_car`); of "motor vehicle" in `DEF-NRS-484A-305` (cited by `ru.truck`); of "motor vehicle" in `DEF-NRS-486-041` (cited by `ru.motorcycle`, `ru.trimobile`); of "motor vehicle" in `DEF-NRS-486-057` (cited by `ru.trimobile`); of "motor vehicle" in `DEF-LVMC-11-02-170` (itself the meaning of a word listed here); of "motor vehicle" in `DEF-NRS-484A-160` (itself the meaning of a word listed here); of "motor vehicle" in `DEF-NRS-486-015` (itself the meaning of a word listed here); of "motor vehicle" in `DEF-NRS-484A-235` (itself the meaning of a word listed here); of "motor vehicle" in `DEF-NRS-482A-030` (itself the meaning of a word listed here)
- `DEF-LVMC-11-02-170`, the meaning of "trailer" in `DEF-LVMC-11-02-070` (cited by `ru.commercial_motor_vehicle`); of "trailer" in `DEF-LVMC-11-02-110` (itself the meaning of a word listed here)
- `DEF-NRS-484A-025`, the meaning of "bicycle" in `DEF-LVMC-11-02-082` (cited by `ru.electric_bicycle`); of "bicycle" in `DEF-NRS-484B-017` (cited by `ru.electric_bicycle`)
- `DEF-NRS-484A-125`, the meaning of "moped" in `DEF-LVMC-11-02-082` (cited by `ru.electric_bicycle`); of "moped" in `DEF-NRS-484A-025` (cited by `ru.bicycle`); of "moped" in `DEF-NRS-484A-135` (cited by `ru.motorcycle`, `ru.trimobile`); of "moped" in `DEF-NRS-484B-017` (cited by `ru.electric_bicycle`)
- `DEF-NRS-484A-135`, the meaning of "motorcycle" in `DEF-LVMC-11-02-082` (cited by `ru.electric_bicycle`); of "motorcycle" in `DEF-NRS-484A-160` (itself the meaning of a word listed here)
- `DEF-LVMC-11-02-083`, the meaning of "electric scooter" in `DEF-LVMC-11-02-082` (cited by `ru.electric_bicycle`)
- `DEF-NRS-484A-080`, the meaning of "driver" in `DEF-LVMC-11-02-090` (cited by `ru.limousine`); of "driver" in `DEF-LVMC-11-02-120` (cited by `ru.transit_bus`); of "driver" in `DEF-LVMC-11-02-150` (cited by `ru.tour_or_shuttle_bus`); of "driver" in `DEF-NRS-484A-135` (cited by `ru.motorcycle`, `ru.trimobile`); of "driver" in `DEF-NRS-484A-230` (cited by `ru.school_bus`); of "driver" in `DEF-NRS-484A-270` (cited by `ru.taxicab`); of "driver" in `DEF-NRS-486-041` (cited by `ru.motorcycle`, `ru.trimobile`); of "driver" in `DEF-NRS-486-015` (itself the meaning of a word listed here)
- `DEF-NRS-484A-320`, the meaning of "vehicle" in `DEF-LVMC-11-02-120` (cited by `ru.transit_bus`); of "vehicle" in `DEF-NRS-484A-020` (cited by `ru.emergency_vehicle`, `ru.fire_apparatus`); of "vehicle" in `DEF-NRS-484A-030` (cited by `ru.bus`, `ru.school_bus`, `ru.tour_or_shuttle_bus`, `ru.transit_bus`); of "vehicle" in `DEF-NRS-484A-082` (cited by `ru.electric_scooter`); of "vehicle" in `DEF-NRS-484A-125` (cited by `ru.moped`); of "vehicle" in `DEF-NRS-484A-230` (cited by `ru.school_bus`); of "vehicle" in `DEF-NRS-484A-280` (cited by `ru.tow_car`); of "vehicle" in `DEF-NRS-486-038` (cited by `ru.moped`); of "vehicle" in `DEF-NRS-484A-130` (itself the meaning of a word listed here); of "vehicle" in `DEF-LVMC-11-02-170` (itself the meaning of a word listed here); of "vehicle" in `DEF-NRS-484A-080` (itself the meaning of a word listed here); of "vehicle" in `DEF-NRS-484A-285` (itself the meaning of a word listed here); of "vehicle" in `DEF-NRS-484A-055` (itself the meaning of a word listed here); of "vehicle" in `DEF-NRS-486-015` (itself the meaning of a word listed here); of "vehicle" in `DEF-LVMC-11-02-110` (itself the meaning of a word listed here); of "vehicle" in `DEF-NRS-484A-235` (itself the meaning of a word listed here); of "vehicle" in `DEF-NRS-482A-036` (itself the meaning of a word listed here); of "vehicle" in `DEF-NRS-484A-150` (itself the meaning of a word listed here); of "vehicle" in `DEF-NRS-484A-175` (itself the meaning of a word listed here)
- `DEF-LVMC-11-02-090`, the meaning of "limousine" in `DEF-LVMC-11-02-150` (cited by `ru.tour_or_shuttle_bus`)
- `DEF-NRS-484A-285`, the meaning of "traffic" in `DEF-NRS-484A-020` (cited by `ru.emergency_vehicle`, `ru.fire_apparatus`); of "traffic" in `DEF-NRS-484A-095` (itself the meaning of a word listed here); of "traffic" in `DEF-NRS-484A-195` (itself the meaning of a word listed here); of "traffic" in `DEF-NRS-484A-115` (itself the meaning of a word listed here)
- `DEF-NRS-484A-270`, the meaning of "taxicab" in `DEF-NRS-484A-030` (cited by `ru.bus`, `ru.school_bus`, `ru.tour_or_shuttle_bus`, `ru.transit_bus`)
- `DEF-NRS-484A-081`, the meaning of "electric bicycle" in `DEF-NRS-484A-125` (cited by `ru.moped`); of "electric bicycle" in `DEF-NRS-484A-135` (cited by `ru.motorcycle`, `ru.trimobile`); of "electric bicycle" in `DEF-NRS-484A-130` (itself the meaning of a word listed here); of "electric bicycle" in `DEF-NRS-484A-320` (itself the meaning of a word listed here)
- `DEF-NRS-484B-017`, the meaning of "electric bicycle" in `DEF-NRS-484A-125` (cited by `ru.moped`); of "electric bicycle" in `DEF-NRS-484A-135` (cited by `ru.motorcycle`, `ru.trimobile`); of "electric bicycle" in `DEF-NRS-486-038` (cited by `ru.moped`); of "electric bicycle" in `DEF-NRS-486-041` (cited by `ru.motorcycle`, `ru.trimobile`); of "electric bicycle" in `DEF-NRS-484A-130` (itself the meaning of a word listed here); of "electric bicycle" in `DEF-NRS-484A-320` (itself the meaning of a word listed here)
- `DEF-NRS-484A-082`, the meaning of "electric scooter" in `DEF-NRS-484A-125` (cited by `ru.moped`); of "electric scooter" in `DEF-NRS-484A-130` (itself the meaning of a word listed here); of "electric scooter" in `DEF-NRS-484A-320` (itself the meaning of a word listed here)
- `DEF-NRS-482-029`, the meaning of "electric personal assistive mobility device" in `DEF-NRS-484A-165` (cited by `ru.pedestrian`); of "electric personal assistive mobility device" in `DEF-NRS-484A-320` (itself the meaning of a word listed here)
- `DEF-NRS-484A-160`, the meaning of "passenger car" in `DEF-NRS-484A-230` (cited by `ru.school_bus`)
- `DEF-NRS-484A-055`, the meaning of "commercial vehicle" in `DEF-NRS-484A-230` (cited by `ru.school_bus`)
- `DEF-NRS-484A-030`, the meaning of "bus" in `DEF-NRS-484A-230` (cited by `ru.school_bus`)
- `DEF-NRS-484B-018`, the meaning of "electric scooter" in `DEF-NRS-484B-017` (cited by `ru.electric_bicycle`)
- `DEF-NRS-482-0295`, the meaning of "electric scooter" in `DEF-NRS-486-038` (cited by `ru.moped`); of "electric scooter" in `DEF-NRS-486-041` (cited by `ru.motorcycle`, `ru.trimobile`)
- `DEF-NRS-486-015`, the meaning of "autocycle" in `DEF-NRS-486-041` (cited by `ru.motorcycle`, `ru.trimobile`)
- `DEF-NRS-486-038`, the meaning of "moped" in `DEF-NRS-486-041` (cited by `ru.motorcycle`, `ru.trimobile`)
- `DEF-NRS-486-041`, the meaning of "motorcycle" in `DEF-NRS-486-057` (cited by `ru.trimobile`); of "motorcycle" in `DEF-NRS-486-015` (itself the meaning of a word listed here)
- `DEF-LVMC-11-02-070`, the meaning of "commercial vehicle" in `DEF-LVMC-11-02-170` (itself the meaning of a word listed here)
- `DEF-LVMC-11-02-110`, the meaning of "recreational vehicle" in `DEF-LVMC-11-02-170` (itself the meaning of a word listed here)
- `DEF-NRS-484A-235`, the meaning of "semitrailer" in `DEF-LVMC-11-02-170` (itself the meaning of a word listed here)
- `DEF-NRS-482A-030`, the meaning of "autonomous vehicle" in `DEF-NRS-484A-080` (itself the meaning of a word listed here)
- `DEF-NRS-482A-025`, the meaning of "automated driving system" in `DEF-NRS-484A-080` (itself the meaning of a word listed here); of "automated driving system" in `DEF-NRS-482A-030` (itself the meaning of a word listed here); of "automated driving system" in `DEF-NRS-482A-036` (itself the meaning of a word listed here)
- `DEF-NRS-482A-036`, the meaning of "fully autonomous vehicle" in `DEF-NRS-484A-080` (itself the meaning of a word listed here); of "fully autonomous vehicle" in `DEF-NRS-482A-030` (itself the meaning of a word listed here)
- `DEF-NRS-484A-150`, the meaning of "owner" in `DEF-NRS-484A-080` (itself the meaning of a word listed here)
- `DEF-NRS-484A-095`, the meaning of "highway" in `DEF-NRS-484A-320` (itself the meaning of a word listed here); of "highway" in `DEF-NRS-484A-285` (itself the meaning of a word listed here); of "highway" in `DEF-NRS-484A-195` (itself the meaning of a word listed here); of "highway" in `DEF-NRS-484A-115` (itself the meaning of a word listed here)
- `DEF-NRS-484A-165`, the meaning of "pedestrian" in `DEF-NRS-484A-285` (itself the meaning of a word listed here)
- `DEF-NRS-484A-175`, the meaning of "pole trailer" in `DEF-NRS-484A-235` (itself the meaning of a word listed here)
- `DEF-NRS-484A-195`, the meaning of "public authority" in `DEF-NRS-484A-095` (itself the meaning of a word listed here)
- `DEF-NRS-484A-115`, the meaning of "local authority" in `DEF-NRS-484A-195` (itself the meaning of a word listed here)
- `DEF-NRS-484A-045`, the meaning of "city" in `DEF-NRS-484A-115` (itself the meaning of a word listed here)
- "vehicle" in `DEF-NRS-482-0295` (cited by `ru.electric_scooter`): the precedence withholds `DEF-NRS-484A-320` as its meaning, and no definition here explains it
- "vehicle" in `DEF-NRS-484B-018` (cited by `ru.electric_scooter`): the precedence withholds `DEF-NRS-484A-320` as its meaning, and no definition here explains it


### The classes of road users of the ontology

- `ru.bicycle`: a human-powered wheeled vehicle ridden by a person. Legal classification: the source lists this class for a road user only where it confirms that the road user is a bicycle under NRS 484A.025, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification and measures no wheel size or wheel count)
- `ru.bus`: a bus. Legal classification: the source lists this class for a road user only where it confirms that the road user is a bus under NRS 484A.030, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification and checks no evidence of the conditions that definition states)
- `ru.child`: pedestrian who is visibly a child. This class describes a pedestrian person, not a vehicle or device.
- `ru.commercial_motor_vehicle`: a commercial vehicle. Legal classification: the source lists this class for a road user only where it confirms that the road user is a commercial vehicle under LVMC 11.02.070, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification and checks no evidence of its maintenance or use). A motor vehicle tracked on its own carries the class only where the source confirms that the motor vehicle by itself is a commercial vehicle under that definition. A motor vehicle and the trailer it draws are a commercial vehicle as a combination only where the source tracks them as one road user (`ru.vehicle_combination`), which then carries the class; where the source tracks them apart, the combination is no road user, and a trailer tracked on its own never carries the class
- `ru.electric_bicycle`: an electric bicycle. Legal classification: the source lists this class for a road user only where it confirms that the road user is an electric bicycle under both NRS 484B.017 (to which NRS 484A.081 ascribes the term's meaning) and LVMC 11.02.082, and lists it for every road user it confirms under both; the two state the same conditions but each excludes an electric scooter as its own code defines one, so the source marks the class unobserved where the two disagree on the road user, as it does where it cannot decide (the pipeline trusts that classification and asks for no measurement of motor power, speed or pedals); **class** attribute as those definitions label it **Not a stand-in for:** a bicycle without a motor, a moped or a motor vehicle — how the class enters a law is that law's words, as its definitions state them
- `ru.electric_scooter`: a standing or seated electric scooter with handlebars. Legal classification: the source lists this class for a road user only where it confirms that the road user is an electric scooter under one of NRS 484B.018, NRS 484A.082 and NRS 482.0295, which state the same conditions and so admit the same road users (this holds of these three definitions only), and under LVMC 11.02.083 as well, and lists it for every road user it confirms under both (under any of the three, and under LVMC 11.02.083); LVMC 11.02.083 states the same conditions but leaves out a scooter designed primarily as an assistive device for a person whose walking is impaired, so the source marks the class unobserved where the two disagree on the road user, as it does where it cannot decide (the pipeline trusts that classification and measures no weight or speed)
- `ru.emergency_vehicle`: an authorized emergency vehicle. Legal classification: the source lists this class for a road user only where it confirms that the road user is an authorized emergency vehicle under NRS 484A.020, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification and checks no evidence of the vehicle's propulsion, designation or equipment); **kind** ∈ {police, fire, ambulance, other} **Not a stand-in for:** a warning lamp or a siren in use now, a response to an emergency now, or an official duty being performed now — the class records the vehicle's authorized kind and never shows any of them
- `ru.fire_apparatus`: a motor vehicle the source classifies as fire apparatus intended for firefighting (the pipeline checks no evidence of its propulsion, equipment or present activity); this class records the vehicle's fixed kind and does not by itself establish that it is an authorized emergency vehicle under NRS 484A.020 **Not a stand-in for:** `ru.emergency_vehicle`, a warning lamp or siren in use now, or a response to a fire now
- `ru.limousine`: a limousine. Legal classification: the source lists this class for a road user only where it confirms that the road user is a limousine under LVMC 11.02.090, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification and checks no evidence of the conditions that definition states) **Not a stand-in for:** a taxicab (`ru.taxicab`), or a tour or shuttle bus (`ru.tour_or_shuttle_bus`)
- `ru.moped`: a low-power two- or three-wheeler with a small engine or motor. Legal classification: the source lists this class for a road user only where it confirms that the road user is a moped under one of NRS 484A.125 and NRS 486.038, which state the same conditions and so admit the same road users (this holds of these two definitions only), and lists it for every road user it confirms under either of them, marking the class unobserved where it cannot decide (the pipeline trusts that classification and measures no engine output, displacement or speed)
- `ru.motor_vehicle`: a self-propelled vehicle other than a rail vehicle; excludes the powered two-wheelers a jurisdiction classes separately below, and the cycles and scooters it classes apart from motor vehicles (bicycles, electric bicycles, electric scooters) **Not a stand-in for:** "vehicle" as a legal aggregate — which classes count as a vehicle is declared by the reading
- `ru.motorcycle`: a motorcycle. Legal classification: the source lists this class for a road user only where it confirms that the road user is a motorcycle under both NRS 484A.135 and NRS 486.041, and lists it for every road user it confirms under both; the two state the same conditions except that NRS 486.041 also leaves out an autocycle, so the source marks the class unobserved where the two disagree on the road user, as it does where it cannot decide (the pipeline trusts that classification and checks no evidence of the conditions that definition states); the source declares it only where it confirms that the vehicle is equipped with a seat or saddle for its rider (the pipeline trusts that declaration and checks no evidence of the equipment)
- `ru.official_vehicle`: a motor vehicle in official or contracted road service, identifiable by livery or equipment; the source declares this class only for a road user it classifies as a motor vehicle (the pipeline checks no evidence of its propulsion); **kind** ∈ {tow, utility, highway_maintenance, incident_management, regulatory_agency, coroner, armored_car, municipal, postal, other} **Not a stand-in for:** an emergency vehicle
- `ru.pedestrian`: a person on foot, in a manual or motorized wheelchair, or on a device the jurisdiction treats as on foot. For this pipeline, the road user is the person, including a person using a wheelchair or such a device; the wheelchair or device is how that person moves, not a separately tracked road user. The source classifies that road user as a pedestrian, not as a vehicle or motor vehicle. A definition limited to vehicles or devices does not admit the person by virtue of the wheelchair or device they use. Legal classification: the source lists this class for a road user only where it confirms that the road user is a pedestrian under NRS 484A.165, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification and measures nothing of the wheelchair or the device) **Not a stand-in for:** a person on a bicycle or scooter
- `ru.pedestrian_with_white_cane_or_guide_animal`: a pedestrian the source records as wholly or partially blind, identified by carrying a white or white-and-red cane or walking stick, being accompanied by a guide or service animal, or being led or assisted by another person; a pedestrian the source does not record so is not of the class. The class does not tell these marks apart. This class describes a pedestrian person, not a vehicle or device.
- `ru.rail_vehicle`: a train, tram, streetcar or other device used only on fixed rails
- `ru.school_bus`: a school bus. Legal classification: the source lists this class for a road user only where it confirms that the road user is a school bus under NRS 484A.230, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification and checks no evidence of the conditions that definition states); it lists `ru.bus` as well only where it confirms that the vehicle is a bus under NRS 484A.030, and neither class implies the other
- `ru.taxicab`: a taxicab. Legal classification: the source lists this class for a road user only where it confirms that the road user is a taxicab under both NRS 484A.270 and LVMC 11.02.140, and lists it for every road user it confirms under both; the two state different conditions (the one a vehicle's design capacity and its carrying passengers for a fee, the other its licence to provide taxicab service), so the source marks the class unobserved where the two disagree on the road user, as it does where it cannot decide (the pipeline trusts that classification and checks no evidence of the conditions those definitions state)
- `ru.tour_or_shuttle_bus`: a tour bus or a shuttle bus. Legal classification: the source lists this class for a road user only where it confirms that the road user is a tour bus or shuttle bus under LVMC 11.02.150, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification and checks no evidence of the conditions that definition states); it lists `ru.bus` as well only where it confirms that the vehicle is a bus under NRS 484A.030, and neither class implies the other **Not a stand-in for:** a transit bus on a public route (`ru.transit_bus`), or a limousine (`ru.limousine`)
- `ru.tow_car`: a tow car. Legal classification: the source lists this class for a road user only where it confirms that the road user is a tow car under NRS 484A.280, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification and checks no evidence of its equipment or of its exclusive use) **Not a stand-in for:** a vehicle in official or contracted towing service (`ru.official_vehicle` kind `tow`), towing or assisting a vehicle now, or a vehicle drawing a trailer (`ru.vehicle_combination`)
- `ru.trailer`: a vehicle without motor power, built to be drawn by a motor vehicle (a trailer or a semitrailer), tracked by the source as a road user of its own **Not a stand-in for:** the vehicle drawing it, or a drawing vehicle and what it draws tracked as one body (`ru.vehicle_combination`)
- `ru.transit_bus`: an RTC bus. Legal classification: the source lists this class for a road user only where it confirms that the road user is an RTC bus under LVMC 11.02.120, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification and checks no evidence of its owner or operator, its capacity or its marking); it lists `ru.bus` as well only where it confirms that the vehicle is a bus under NRS 484A.030, and neither class implies the other
- `ru.trimobile`: a motor vehicle with handlebars and a saddle seat, designed to travel with three wheels in contact with the ground, at least one of them power driven. Legal classification: the source lists this class for a road user only where it confirms that the road user is a trimobile under NRS 486.057, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification); it lists `ru.motorcycle` as well only where it confirms that the vehicle is a motorcycle under both NRS 484A.135 and NRS 486.041, and neither class implies the other **Not a stand-in for:** a motorcycle with a sidecar — it is no trimobile, though it may travel on three wheels
- `ru.truck`: motor vehicle for carrying goods, with a body built for that purpose. Legal classification: the source lists this class for a road user only where it confirms that the road user is a truck under NRS 484A.305, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification)
- `ru.vehicle_combination`: a motor vehicle together with the vehicle or vehicles it draws (a truck tractor and a semitrailer, a car and a trailer), tracked by the source as one body **Not a stand-in for:** either unit tracked on its own — a drawn unit is `ru.trailer`, the drawing vehicle keeps its own class


### The proposed classification

```json
{
 "aggregate_id": "DEF-NRS-484A-030::bus",
 "term": "bus",
 "definition": "DEF-NRS-484A-030",
 "classifications": [
  {
   "class": "ru.bicycle",
   "status": "excluded",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-320",
     "words": "Devices moved by human power or used exclusively upon stationary rails"
    },
    {
     "definition": "DEF-NRS-484A-025",
     "words": "a device propelled by human power upon which a person may ride"
    }
   ],
   "reason": "A bicycle is propelled by human power, and the vehicle definition excepts devices moved by human power, so no bicycle is a vehicle and none can be a bus."
  },
  {
   "class": "ru.bus",
   "status": "included",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-030",
     "words": "a vehicle owned by the State, a political subdivision or a private school or nursery, designed for carrying more than 10 passengers and used for the transportation of persons"
    },
    {
     "definition": "DEF-NRS-484A-030",
     "words": "or a vehicle, other than a taxicab, designed and used for the transportation of persons for compensation"
    }
   ],
   "reason": "The class's legal classification is under this very definition, so every condition it states holds of each member.",
   "basis": [
    {
     "class": "ru.bus",
     "words": "the source lists this class for a road user only where it confirms that the road user is a bus under NRS 484A.030, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide"
    }
   ]
  },
  {
   "class": "ru.child",
   "status": "excluded",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-320",
     "words": "every device in, upon or by which any person or property is or may be transported or drawn upon a highway"
    },
    {
     "definition": "DEF-NRS-484A-165",
     "words": "a person afoot"
    }
   ],
   "reason": "A child pedestrian is a person afoot rather than a device, so no member is a vehicle and none can be a bus."
  },
  {
   "class": "ru.commercial_motor_vehicle",
   "status": "covered",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-030",
     "words": "or a vehicle, other than a taxicab, designed and used for the transportation of persons for compensation"
    }
   ],
   "reason": "A charter motor coach that is maintained primarily for a charter company's business and is designed and used to carry hired passengers for compensation is a commercial vehicle under LVMC 11.02.070 and also meets the words; every member the words admit is confirmed a bus under NRS 484A.030 and so carries ru.bus.",
   "covered_by": [
    "ru.bus"
   ],
   "basis": [
    {
     "class": "ru.commercial_motor_vehicle",
     "words": "the source lists this class for a road user only where it confirms that the road user is a commercial vehicle under LVMC 11.02.070"
    },
    {
     "class": "ru.bus",
     "words": "the source lists this class for a road user only where it confirms that the road user is a bus under NRS 484A.030, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide"
    }
   ]
  },
  {
   "class": "ru.electric_bicycle",
   "status": "excluded",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-320",
     "words": "Electric bicycles"
    }
   ],
   "reason": "The vehicle definition excepts electric bicycles as NRS 484B.017 defines them, and the class is confirmed under that definition, so no member is a vehicle."
  },
  {
   "class": "ru.electric_scooter",
   "status": "excluded",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-320",
     "words": "An electric scooter"
    }
   ],
   "reason": "The vehicle definition excepts an electric scooter under NRS 484A.082, which admits the same road users as the definitions the class is confirmed under, so no member is a vehicle."
  },
  {
   "class": "ru.emergency_vehicle",
   "status": "covered",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-030",
     "words": "a vehicle owned by the State, a political subdivision or a private school or nursery, designed for carrying more than 10 passengers and used for the transportation of persons"
    }
   ],
   "reason": "The words do not decide whether an authorized emergency vehicle is admitted, since nothing in them includes or excludes a state-owned emergency vehicle designed for more than 10 passengers; any member they admit would carry ru.bus, which is included and listed for every road user confirmed a bus under this definition.",
   "covered_by": [
    "ru.bus"
   ],
   "basis": [
    {
     "class": "ru.bus",
     "words": "the source lists this class for a road user only where it confirms that the road user is a bus under NRS 484A.030, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide"
    }
   ]
  },
  {
   "class": "ru.fire_apparatus",
   "status": "covered",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-030",
     "words": "a vehicle owned by the State, a political subdivision or a private school or nursery, designed for carrying more than 10 passengers and used for the transportation of persons"
    }
   ],
   "reason": "The words do not decide whether fire apparatus is admitted, since they neither include nor exclude a crew carrier owned by a political subdivision and designed for more than 10 persons; any member they admit would carry ru.bus, which is included and listed for every road user confirmed a bus under this definition.",
   "covered_by": [
    "ru.bus"
   ],
   "basis": [
    {
     "class": "ru.bus",
     "words": "the source lists this class for a road user only where it confirms that the road user is a bus under NRS 484A.030, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide"
    }
   ]
  },
  {
   "class": "ru.limousine",
   "status": "covered",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-030",
     "words": "or a vehicle, other than a taxicab, designed and used for the transportation of persons for compensation"
    },
    {
     "definition": "DEF-NRS-484A-270",
     "words": "a motor vehicle designed or constructed to accommodate and transport not more than six passengers, including the driver, and used to transport passengers for a charge or fee"
    }
   ],
   "reason": "A licensed limousine that is designed for ten persons including the driver and is used to carry hired passengers for a fee is not a taxicab under NRS 484A.270, because it carries more than six, so it meets the second branch; every member the words admit is confirmed a bus and so carries ru.bus.",
   "covered_by": [
    "ru.bus"
   ],
   "basis": [
    {
     "class": "ru.limousine",
     "words": "the source lists this class for a road user only where it confirms that the road user is a limousine under LVMC 11.02.090"
    },
    {
     "class": "ru.bus",
     "words": "the source lists this class for a road user only where it confirms that the road user is a bus under NRS 484A.030, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide"
    }
   ]
  },
  {
   "class": "ru.moped",
   "status": "covered",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-030",
     "words": "or a vehicle, other than a taxicab, designed and used for the transportation of persons for compensation"
    }
   ],
   "reason": "The words do not decide whether a moped, which is a vehicle, is ever designed and used to carry persons for compensation; any member they admit would carry ru.bus, which is included and listed for every road user confirmed a bus under this definition.",
   "covered_by": [
    "ru.bus"
   ],
   "basis": [
    {
     "class": "ru.bus",
     "words": "the source lists this class for a road user only where it confirms that the road user is a bus under NRS 484A.030, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide"
    }
   ]
  },
  {
   "class": "ru.motor_vehicle",
   "status": "covered",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-030",
     "words": "a vehicle owned by the State, a political subdivision or a private school or nursery, designed for carrying more than 10 passengers and used for the transportation of persons"
    }
   ],
   "reason": "A self-propelled motor coach owned by a county, designed for 40 passengers and used to transport persons, meets the words; every member the words admit is confirmed a bus and so carries ru.bus.",
   "covered_by": [
    "ru.bus"
   ],
   "basis": [
    {
     "class": "ru.motor_vehicle",
     "words": "a self-propelled vehicle other than a rail vehicle"
    },
    {
     "class": "ru.bus",
     "words": "the source lists this class for a road user only where it confirms that the road user is a bus under NRS 484A.030, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide"
    }
   ]
  },
  {
   "class": "ru.motorcycle",
   "status": "covered",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-030",
     "words": "or a vehicle, other than a taxicab, designed and used for the transportation of persons for compensation"
    }
   ],
   "reason": "The words do not decide whether a motorcycle is ever designed and used to carry persons for compensation; any member they admit would carry ru.bus, which is included and listed for every road user confirmed a bus under this definition.",
   "covered_by": [
    "ru.bus"
   ],
   "basis": [
    {
     "class": "ru.bus",
     "words": "the source lists this class for a road user only where it confirms that the road user is a bus under NRS 484A.030, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide"
    }
   ]
  },
  {
   "class": "ru.official_vehicle",
   "status": "covered",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-030",
     "words": "a vehicle owned by the State, a political subdivision or a private school or nursery, designed for carrying more than 10 passengers and used for the transportation of persons"
    }
   ],
   "reason": "The words do not decide whether a motor vehicle in official service is admitted, since they neither include nor exclude a municipal vehicle designed for more than 10 passengers; any member they admit would carry ru.bus, which is included and listed for every road user confirmed a bus under this definition.",
   "covered_by": [
    "ru.bus"
   ],
   "basis": [
    {
     "class": "ru.bus",
     "words": "the source lists this class for a road user only where it confirms that the road user is a bus under NRS 484A.030, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide"
    }
   ]
  },
  {
   "class": "ru.pedestrian",
   "status": "excluded",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-165",
     "words": "a person afoot, a person in a manual or motorized wheelchair, or a person on an electric personal assistive mobility device"
    },
    {
     "definition": "DEF-NRS-484A-320",
     "words": "every device in, upon or by which any person or property is or may be transported or drawn upon a highway"
    }
   ],
   "reason": "A pedestrian is a person rather than a device, and a definition limited to vehicles does not admit the person by virtue of the wheelchair or device they use, so no member is a bus."
  },
  {
   "class": "ru.pedestrian_with_white_cane_or_guide_animal",
   "status": "excluded",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-165",
     "words": "a person afoot"
    },
    {
     "definition": "DEF-NRS-484A-320",
     "words": "every device in, upon or by which any person or property is or may be transported or drawn upon a highway"
    }
   ],
   "reason": "Members of this class are pedestrian persons rather than devices, so none is a vehicle and none can be a bus."
  },
  {
   "class": "ru.rail_vehicle",
   "status": "excluded",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-320",
     "words": "Devices moved by human power or used exclusively upon stationary rails"
    }
   ],
   "reason": "Every member is a device used only on fixed rails, and the vehicle definition excepts such devices, so none is a vehicle."
  },
  {
   "class": "ru.school_bus",
   "status": "covered",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-030",
     "words": "a vehicle owned by the State, a political subdivision or a private school or nursery, designed for carrying more than 10 passengers and used for the transportation of persons"
    }
   ],
   "reason": "A school bus owned by a school district, designed for 40 passengers and regularly used to transport children to school, meets the words; every member the words admit is confirmed a bus and so carries ru.bus.",
   "covered_by": [
    "ru.bus"
   ],
   "basis": [
    {
     "class": "ru.school_bus",
     "words": "the source lists this class for a road user only where it confirms that the road user is a school bus under NRS 484A.230"
    },
    {
     "class": "ru.school_bus",
     "words": "it lists `ru.bus` as well only where it confirms that the vehicle is a bus under NRS 484A.030, and neither class implies the other"
    },
    {
     "class": "ru.bus",
     "words": "the source lists this class for a road user only where it confirms that the road user is a bus under NRS 484A.030, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide"
    }
   ]
  },
  {
   "class": "ru.taxicab",
   "status": "covered",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-030",
     "words": "a vehicle owned by the State, a political subdivision or a private school or nursery, designed for carrying more than 10 passengers and used for the transportation of persons"
    },
    {
     "definition": "DEF-NRS-484A-030",
     "words": "or a vehicle, other than a taxicab, designed and used for the transportation of persons for compensation"
    },
    {
     "definition": "DEF-NRS-484A-270",
     "words": "a motor vehicle designed or constructed to accommodate and transport not more than six passengers, including the driver, and used to transport passengers for a charge or fee"
    }
   ],
   "reason": "The taxicab exception reaches only the second branch, and because NRS 484A.270 joins design and construction with \"or\", a taxicab constructed for six passengers but designed for more than 10, and owned by the State, a political subdivision or a private school or nursery, is not excluded from the first branch; the words therefore do not decide whether a member is admitted, and any member they admit would carry ru.bus, which is included and listed for every road user confirmed a bus under this definition.",
   "covered_by": [
    "ru.bus"
   ],
   "basis": [
    {
     "class": "ru.bus",
     "words": "the source lists this class for a road user only where it confirms that the road user is a bus under NRS 484A.030, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide"
    }
   ]
  },
  {
   "class": "ru.tour_or_shuttle_bus",
   "status": "covered",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-030",
     "words": "or a vehicle, other than a taxicab, designed and used for the transportation of persons for compensation"
    }
   ],
   "reason": "A casino shuttle that is designed for 25 persons and used to carry passengers to and from hotels for a fare is not a taxicab and meets the second branch; every member the words admit is confirmed a bus and so carries ru.bus.",
   "covered_by": [
    "ru.bus"
   ],
   "basis": [
    {
     "class": "ru.tour_or_shuttle_bus",
     "words": "the source lists this class for a road user only where it confirms that the road user is a tour bus or shuttle bus under LVMC 11.02.150"
    },
    {
     "class": "ru.tour_or_shuttle_bus",
     "words": "it lists `ru.bus` as well only where it confirms that the vehicle is a bus under NRS 484A.030, and neither class implies the other"
    },
    {
     "class": "ru.bus",
     "words": "the source lists this class for a road user only where it confirms that the road user is a bus under NRS 484A.030, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide"
    }
   ]
  },
  {
   "class": "ru.tow_car",
   "status": "covered",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-030",
     "words": "a vehicle owned by the State, a political subdivision or a private school or nursery, designed for carrying more than 10 passengers and used for the transportation of persons"
    }
   ],
   "reason": "The words do not decide whether a tow car, which is exclusively used for towing or assistance, is ever also designed and used to transport persons as they require; any member they admit would carry ru.bus, which is included and listed for every road user confirmed a bus under this definition.",
   "covered_by": [
    "ru.bus"
   ],
   "basis": [
    {
     "class": "ru.bus",
     "words": "the source lists this class for a road user only where it confirms that the road user is a bus under NRS 484A.030, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide"
    }
   ]
  },
  {
   "class": "ru.trailer",
   "status": "covered",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-320",
     "words": "every device in, upon or by which any person or property is or may be transported or drawn upon a highway"
    },
    {
     "definition": "DEF-NRS-484A-030",
     "words": "a vehicle owned by the State, a political subdivision or a private school or nursery, designed for carrying more than 10 passengers and used for the transportation of persons"
    }
   ],
   "reason": "A drawn unit is a vehicle, and the words do not decide whether a trailer designed for more than 10 passengers is admitted; any member they admit would carry ru.bus, which is included and listed for every road user confirmed a bus under this definition.",
   "covered_by": [
    "ru.bus"
   ],
   "basis": [
    {
     "class": "ru.bus",
     "words": "the source lists this class for a road user only where it confirms that the road user is a bus under NRS 484A.030, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide"
    }
   ]
  },
  {
   "class": "ru.transit_bus",
   "status": "covered",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-030",
     "words": "or a vehicle, other than a taxicab, designed and used for the transportation of persons for compensation"
    }
   ],
   "reason": "An RTC bus that is designed for 40 riders and used to carry fare-paying passengers on a public route is not a taxicab and meets the second branch; every member the words admit is confirmed a bus and so carries ru.bus.",
   "covered_by": [
    "ru.bus"
   ],
   "basis": [
    {
     "class": "ru.transit_bus",
     "words": "the source lists this class for a road user only where it confirms that the road user is an RTC bus under LVMC 11.02.120"
    },
    {
     "class": "ru.transit_bus",
     "words": "it lists `ru.bus` as well only where it confirms that the vehicle is a bus under NRS 484A.030, and neither class implies the other"
    },
    {
     "class": "ru.bus",
     "words": "the source lists this class for a road user only where it confirms that the road user is a bus under NRS 484A.030, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide"
    }
   ]
  },
  {
   "class": "ru.trimobile",
   "status": "covered",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-030",
     "words": "or a vehicle, other than a taxicab, designed and used for the transportation of persons for compensation"
    }
   ],
   "reason": "The words do not decide whether a trimobile is ever designed and used to carry persons for compensation; any member they admit would carry ru.bus, which is included and listed for every road user confirmed a bus under this definition.",
   "covered_by": [
    "ru.bus"
   ],
   "basis": [
    {
     "class": "ru.bus",
     "words": "the source lists this class for a road user only where it confirms that the road user is a bus under NRS 484A.030, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide"
    }
   ]
  },
  {
   "class": "ru.truck",
   "status": "covered",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-030",
     "words": "a vehicle owned by the State, a political subdivision or a private school or nursery, designed for carrying more than 10 passengers and used for the transportation of persons"
    }
   ],
   "reason": "The words do not decide whether a goods-carrying truck is ever also designed and used to transport persons as they require; any member they admit would carry ru.bus, which is included and listed for every road user confirmed a bus under this definition.",
   "covered_by": [
    "ru.bus"
   ],
   "basis": [
    {
     "class": "ru.bus",
     "words": "the source lists this class for a road user only where it confirms that the road user is a bus under NRS 484A.030, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide"
    }
   ]
  },
  {
   "class": "ru.vehicle_combination",
   "status": "covered",
   "quotes": [
    {
     "definition": "DEF-NRS-484A-030",
     "words": "a vehicle owned by the State, a political subdivision or a private school or nursery, designed for carrying more than 10 passengers and used for the transportation of persons"
    }
   ],
   "reason": "The words do not decide whether a drawing vehicle and what it draws, tracked as one body, are admitted as a bus; any member they admit would carry ru.bus, which is included and listed for every road user confirmed a bus under this definition.",
   "covered_by": [
    "ru.bus"
   ],
   "basis": [
    {
     "class": "ru.bus",
     "words": "the source lists this class for a road user only where it confirms that the road user is a bus under NRS 484A.030, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide"
    }
   ]
  }
 ]
}
```


## Verdicts

For each class, exactly one:

- **supported** — the posted words support the proposed status: for `included`, words that admit
  the class (an admitting clause, or a closed enumeration naming it) and no exception that removes
  it; for `excluded`, an exception or a closed enumeration that leaves it out, or admitting words
  that reach no member of the class as its contract describes it; for `covered`, admitting words
  that reach the member of the class the reason names, a road user its contract describes (or, for
  a reason that names no member, the conditions stated under contradicted below), and that
  can reach members of the class only as members of the classes in `covered_by`, each proposed
  `included` or `unresolved`, and contracts (quoted in `basis`) under which every member the words
  may admit within the class carries one of those classes; for `unresolved`, the words decide neither inclusion,
  exclusion nor coverage of the class as its contract describes it. An exception removes
  a class only where it names the class or describes what the class's contract describes; an
  exception about something no class of the ontology covers leaves the other classes decided.
- **contradicted** — the posted words support another decided status (included, excluded or
  covered) than the one proposed. A covered class whose reason names no member the words admit,
  or names one the words do not admit, while the words reach no member of the class as its contract
  describes it, is contradicted: the words support `excluded`. A covered class whose reason names
  no member, while the words and the contracts do not decide whether a member is admitted, is
  supported only where every class in `covered_by` is proposed `included` and its contract,
  quoted in `basis`, states a legal classification under the definition under review (not another
  definition), that the source lists it for every road user it confirms is of that kind, and that
  the source marks it unobserved where it cannot decide; otherwise it is not supported.
- **underdetermined** — the proposal is a decided status, but the words support no decided status.

A source lists every class that applies to a road user and marks unobserved a class it cannot
settle; no class implies another. A covered class is therefore one whose own label adds no
membership evidence: a qualifying road user is shown by a covering class. A coverage claim is
supported only on the posted words and the class contracts: not on a class's name, and not because
a source can label a class of the same name. Where the words admit a member of the class that
carries none of the covering classes, the coverage is not supported. A covering class may itself be
`unresolved`: the coverage then claims only that every member the words may admit carries it, never
that a road user carrying it is admitted. An unobserved covering class yields `unknown`; its possible
absence from the observed labels is not, by itself, a reason to reject otherwise established
coverage. The verifier must still check that the words admit a member of the covered class and that
every admitted member carries a covering class or has that covering class marked unobserved.

Identity and the legal kind it carries (an approved reading with a trust boundary): a source
declares the classes of a road user on evidence of its own, lists every class it so decides, and
marks unobserved a class it cannot decide; the classes are its declaration, which is neither
inferred from appearance nor checked here, and no fact of ownership, seating, payment or a trip is
asked for. Inclusion: where a class's contract states a legal classification (that the source lists the class
only where it confirms the road user is of a kind under a definition the contract cites) and the
definition under review is one it cites, the proposal quotes the classification and the citation in
the class's `basis`, and the class carries that definition in full: every condition of it that
makes a road user of the kind (its design and capacity, its use, its service, its status) holds of a
member of the class, and such a condition is not a ground for `underdetermined` for that class. A
class carries automatically only the definitions its contract cites: a `basis` that rests on a
definition the contract does not cite, or on a term two definitions share, does not support the
status; such a definition is judged from its own words and the meaning of the class's contract, a
judgment about the class and the definition, never a check of a road user's appearance or of the
source's evidence. A condition of equipment holds of a member only where the class's contract
explicitly includes that equipment; an equipment requirement listed apart and not carried by the
contract is never met by the class. A condition of what the road user is doing in the scene is not
identity: operation and conduct (being operated in a manner the law provides, a lamp in use, an
emergency answered or an official duty performed now) are dynamic, are never presumed from a class,
and the rule carries them. A class's name, or a resemblance of its name or of what its contract
describes to the defined term, never qualifies. A class whose legal classification is of a narrower
kind (the kind qualified by a service, a use or a designation) carries the narrower kind only, never
the broader one; no class implies another.
Coverage: a legal classification supports inclusion only. It supports `covered` for a general class
only where the covering class's contract also states that the source lists it for every road user it
confirms is of the kind under the cited definition and marks it unobserved where it cannot decide,
and the proposal quotes that statement in `basis`; otherwise the coverage is not supported, since the
absence of the class proves nothing. For every other class and every definition no legal
classification cites, nothing is supplied: a physical property the words state (a capacity, a
weight, a wheel count, a speed, a propulsion), a condition that the road user be equipped or
operated in a certain manner, and a condition of conduct are judged against the words and the
contract as above, and equipment is carried only where the contract explicitly includes it; the
reading never separates the kinds one class's contract joins.
The pipeline does not independently assess whether equipment meets statutory specifications. A
source-declared class carries identity-defining equipment conditions only where its contract says
so; an unobserved class remains unknown. An observable act, such as using a lamp, is evaluated from
the trace. Where an equipment specification also qualifies that act, omitting the specification
requires an approved scope abstraction and an explicit partial-coverage report. Without that
approval, the qualification remains unresolved; it is never silently treated as satisfied.

Judge from the posted words and the class contracts only; not from what such words usually mean
in other places. A condition of a scene the definition states (where or when a road user is) is
not a class and decides no class. Give a one-sentence reason for each verdict.

## Output

JSON, this schema and nothing more:

```
{"aggregate_id": "<the proposal's aggregate_id>",
 "classifications": [{"class": "<class id>", "verdict": "supported | contradicted | underdetermined", "reason": "<one sentence>"}]}
```

Every class of the proposal appears exactly once.

## Finish

Finish when the JSON is written. No commentary outside it.
