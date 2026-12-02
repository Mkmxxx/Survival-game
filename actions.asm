//inventory indices
.equ    cooked_meat, 0
.equ    raw_meat, 1
.equ    berries, 2
.equ    wood, 3
.equ    water_storage, 4


// reduce hunger and thirst when performing action
.global reduceStats
reduceStats:
    stp x19, x20, [sp, -16]!
    str x30, [sp, -16]!

    mov w19, w0     // save food cost
    mov w20, w1     // save water cost

    // decrease food
    bl getFood
    sub w0, w0, w19
    cmp w0, 0
    b.ge reduce_food_checked
    mov w0, 0   //prevent negative food

reduce_food_checked:
    bl setFood

    // decrease water
    bl getWater
    sub w0, w0, w20
    cmp w0, 0
    b.ge reduce_water_checked
    mov w0, 0   //prevent negative water

reduce_water_checked:
    bl setWater

    bl printFood
    bl printWater

    mov w0, 0
    ldr x30, [sp], 16
    ldp x19, x20, [sp], 16
    ret

// action for hunting
.global hunt
hunt:
    stp x19, x30, [sp, -16]!

    bl getEnergy
    mov w19, w0

    // if less than 15, performs actions at a cost
    cmp w19, 15
    b.lt hunt_low_energy

    // performs action if player has at least 15 energy
    sub w0, w19, 15
    bl setEnergy

    // decrease food and water
    mov w0, 10
    mov w1, 10
    bl reduceStats

    // gain 3 meat
    mov w0, raw_meat
    mov w1, 3
    bl add_inventory

    mov w0, 0
    b hunt_end

hunt_low_energy:
    // depletes energy
    mov w0, 0
    bl setEnergy

    // lose 10 health
    bl getHealth
    sub w0, w0, 10
    cmp w0, 0
    b.ge hunt_health_checked
    mov w0, 0

// gain 1 meat if remaining health is greater than 0
hunt_health_checked:
    bl setHealth

    //print updated health
    bl printHealth

    bl getHealth
    cmp w0, 0
    b.eq hunt_dead

    // gain 1 meat
    mov w0, raw_meat
    mov w1, 1
    bl add_inventory
    mov w0, 0
    b hunt_end

hunt_dead:
    mov w0, -1
    b hunt_end

hunt_end:
    //print updated energy
    bl printEnergy
    ldp x19, x30, [sp], 16
    ret

// action for collecting water
.global gatherWater
gatherWater:
    stp x19, x30, [sp, -16]!

    bl getEnergy
    mov w19, w0

    cmp w19, 10
    b.lt gatherWater_low_energy

    sub w0, w19, 10
    bl setEnergy

    //add 2 water to inventory
    mov w0, water_storage
    mov w1, 2
    bl add_inventory

    //decrease food
    bl getFood
    sub w0,w0,5
    cmp w0,0
    b.ge gatherWater_food_check
    mov w0,0
    b gatherWater_food_check
    
gatherWater_food_check:
    bl setFood
    bl printFood
    //print updated energy
    bl printEnergy
    
    mov w0, 0
    b gatherWater_end

gatherWater_low_energy:
    mov w0, -1
    b gatherWater_end

gatherWater_end:
    ldp x19, x30, [sp], 16
    ret

// action for eating food
.global eat
eat:
    stp x19, x30, [sp, -16]!

    // eat 1 cooked meat
    mov w0, cooked_meat
    mov w1, 1
    bl take_inventory
    cmp w0, 0
    b.eq eat_has_food

    // if no meat in inventory, eat 3 berry
    mov w0, berries
    mov w1, 3
    bl take_inventory
    cmp w0, 0
    b.lt eat_no_food

eat_has_food:
    bl getHealth
    add w0, w0, 10
    cmp w0, 100
    b.le eat_health_checked
    mov w0, 100
    b eat_health_checked

eat_health_checked:
    bl setHealth

    bl getFood
    add w0, w0, 15
    cmp w0, 100
    b.le eat_food_checked
    mov w0, 100

eat_food_checked:
    bl setFood
    bl printFood
    bl printHealth

    mov w0, 0
    b eat_end

eat_no_food:
    mov w0, -1
    b eat_end

eat_end:
    ldp x19, x30, [sp], 16
    ret

// action for drinking water
.global drinkWater
drinkWater:
    stp x19, x30, [sp, -16]!

    // take 1 water
    mov w0, water_storage
    mov w1, 1
    bl take_inventory

    cmp w0, 0
    b.lt drink_no_water

    // restore health
    bl getHealth
    add w0, w0, 10

    cmp w0, 100
    b.le drink_health_checked
    mov w0, 100
    b drink_health_checked

drink_health_checked:
    bl setHealth

    bl getWater
    add w0, w0, 15
    cmp w0, 100
    b.le drink_water_checked
    mov w0, 100

drink_water_checked:
    bl setWater
    bl printWater
    bl printHealth

    mov w0, 0
    b drink_end

drink_no_water:
    mov w0, -1
    b drink_end

drink_end:
    ldp x19, x30, [sp], 16
    ret

// action for exploring, gathers wood and berries
.global explore
explore:
    stp x19, x30, [sp, -16]!

    // check energy
    bl getEnergy
    mov w19, w0

    // does not perform action if not enough energy
    cmp w19, 20
    b.lt explore_low_energy

    // subtract energy
    sub w0, w19, 20
    bl setEnergy

    // collect 3 wood
    mov w0, wood
    mov w1, 3
    bl add_inventory

    // collect 3 berries
    mov w0, berries
    mov w1, 2
    bl add_inventory

    //decrease food and water
    mov w0, 15
    mov w1, 15
    bl reduceStats

    // print updated energy
    bl printEnergy

    mov w0, 0
    b explore_end

explore_low_energy:
    mov w0, -1
    b explore_end

explore_end:
    ldp x19, x30, [sp], 16
    ret

// action for building or upgrading shelter
.global buildShelter
buildShelter:
    stp x19, x30, [sp, -16]!

    bl getEnergy
    mov w19, w0

    cmp w19, 20
    b.lt build_no_resources

    // take 10 wood
    mov w0, wood
    mov w1, 10
    bl take_inventory
    cmp w0, 0
    b.lt build_no_resources

    // subtract energy
    sub w0, w19, 20
    bl setEnergy

    // upgrade shelter
    bl getShelter
    add w0, w0, 20
    cmp w0, 100
    b.le build_shelter_limit_checked
    mov w0, 100
    b build_shelter_limit_checked

build_shelter_limit_checked:
    bl setShelter

    //decrease hunger and thirst
    mov w0, 15
    mov w1, 15
    bl reduceStats

    //print updated energy
    bl printEnergy

    //print updated shelter
    bl printShelter

    mov w0, 0
    b build_end

build_no_resources:
    mov w0, -1
    b build_end

build_end:
    ldp x19, x30, [sp], 16
    ret

.global sleep
sleep:
    stp x19, x30, [sp, -16]!

    bl getEnergy
    mov w19, w0
    add w19,w19,60
    cmp w19, 100
    b.le sleep_energy
    mov w19, 100
    b sleep_energy

sleep_energy:
    mov w0,w19
    bl setEnergy

    bl getFood
    mov w19,w0
    sub w19,w19,20
    mov w0,w19
    cmp w0,0
    b.ge sleep_reduce_water
    mov w0,0
    b sleep_reduce_water

sleep_reduce_water:
    bl setFood
    bl getWater
    mov w19,w0
    sub w19,w19,20
    mov w0,w19
    cmp w0,0
    b.ge sleep_end
    mov w0,0
    b sleep_end

sleep_end:
    bl setWater
    bl printEnergy
    bl printFood
    bl printWater
    ldp x19, x30, [sp], 16
    mov w0,0
    ret

.global cook
cook:
    stp x19, x30, [sp, -16]!
    bl getEnergy
    mov w19, w0
    // if less than 5, does not cook
    cmp w19, 5
    b.le cook_no_energy

    // take 1 wood
    mov w0, wood
    mov w1, 1
    bl take_inventory
    cmp w0, 0
    b.lt cook_no_wood

    mov w0, raw_meat
    mov w1, 1
    bl take_inventory
    cmp w0,0
    b.lt no_raw_meat

    mov w0, cooked_meat
    mov w1,1
    bl add_inventory

    sub w0, w19, 10
    bl setEnergy

    bl printEnergy
    mov w0,0
    b cook_end

cook_no_energy:
    mov w0,-1
    b cook_end

cook_no_wood:
    mov w0,-1
    b cook_end

no_raw_meat:
    mov w0,-1
    b cook_end

cook_end:
    ldp x19, x30, [sp], 16
    ret
