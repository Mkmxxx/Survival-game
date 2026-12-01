.data
print_actions: .string "Choose an action:\n\n(1) Hunt\n(2) Gather water\n(3) Eat\n(4) Drink water\n(5) Explore\n(6) Build shelter\n(7) Sleep\n(8) Cook\n(9) Quit\n"
input: .string "%d"
number: .word 0
print_bad_action: .string "The action chosen could not be executed.\n"
death: .string "Your health has reached 0 so you have died.\n"
win: .string "Congratulations, you have survived the 30 days with %d health left!\n"
new_day: .string "\nDay %d\n"
introduction: .string "Hello, this is a 30 day survival game where the player will take 5 actions per day \nto build shelter, eat food, drink water and more. Every 5 days there will be a storm that will harm you if your shelter is not high enough with the storm being worse later in the game.\n If sleep is the action selected it will end the day. Don't let your health reach 0 and have fun.\n"


.global main
.text
main:
    stp x19,x20,[sp,#-16]!
    stp x21,x30,[sp,#-16]!
    mov x19,30 // number of days
    mov x20,1 // start day
    ldr x0,=introduction
    bl printf

game_loop:
    bl storm
    bl getHealth
    cmp x0,0
    b.le lose

    cmp x20,x19
    b.gt won
    ldr x0,=new_day
    mov x1,x20
    bl printf
    bl printHealth
    bl printFood
    bl printWater
    bl printShelter
    bl printEnergy
    ldr x0, =print_actions
    bl printf
    mov x21,1 // action count
    b actions_loop

actions_loop:
    cmp x21,5
    b.gt check_food
    bl view_inventory
    ldr x0,=input
    ldr x1,=number
    bl scanf
    ldr x1, =number
    ldr w5, [x1] // stores the user choice
    cmp w5,1
    b.eq hunting
    cmp w5,2
    b.eq gathering
    cmp w5,3
    b.eq eating
    cmp w5,4
    b.eq drinking
    cmp w5,5
    b.eq exploring
    cmp w5,6
    b.eq building
    cmp w5,7
    b.eq sleeping
    cmp w5,8
    b.eq cooking
    cmp w5,9
    b.eq quit
    b bad_action

hunting:
    bl hunt
    cmp w0,0
    b.ne bad_action
    add x21,x21,1
    b actions_loop
gathering:
    bl gatherWater
    cmp w0,0
    b.ne bad_action
    add x21,x21,1
    b actions_loop
eating:
    bl eat
    cmp w0,0
    b.ne bad_action
    add x21,x21,1
    b actions_loop
drinking:
    bl drinkWater
    cmp w0,0
    b.ne bad_action
    add x21,x21,1
    b actions_loop
exploring:
    bl explore
    cmp w0,0
    b.ne bad_action
    add x21,x21,1
    b actions_loop
building:
    bl buildShelter
    cmp w0,0
    b.ne bad_action
    add x21,x21,1
    b actions_loop
sleeping:
    b check_food
cooking:
    bl cook
    cmp w0,0
    b.ne bad_action
    add x21,x21,1
    b actions_loop
quit:
    b end_game

bad_action:
    ldr x0,=print_bad_action
    bl printf
    add x21,x21,1
    b actions_loop

check_food:
    bl getFood
    cmp x0,0
    b.gt check_water
    bl getHealth
    sub x0,x0,10
    bl setHealth
    b check_water
check_water:
    bl getWater
    cmp x0,0
    b.gt check_health_end
    bl getHealth
    sub x0,x0,10
    bl setHealth
    b check_health_end
check_health_end:
    bl getHealth
    cmp x0,0
    b.gt start_new_day
    b lose

start_new_day:
    bl sleep
    add x20,x20,1
    b game_loop

won:
    bl getHealth
    mov x1,x0
    ldr x0,=win
    bl printf
    b end_game

lose:
    ldr x0, =death
    bl printf
    b end_game

end_game:
    ldp x21,x30,[sp],#16
    ldp x19,x20,[sp],#16
    mov x0,#0
    ret

storm:
    str x30, [sp, -16]!
    cmp x20,5
    b.eq small_storm
    cmp x20,10
    b.eq small_storm
    cmp x20,15
    b.eq medium_storm
    cmp x20,20
    b.eq medium_storm
    cmp x20,25
    b.eq large_storm
    cmp x20,30
    b.eq large_storm
    b storm_end

small_storm:
    bl getShelter
    cmp x0,35
    b.lt lose_small
    sub x0,x0,15
    bl setShelter
    b storm_end

lose_small:
    sub x0,x0,15
    cmp x0,0
    b.ge small_shelter_checked
    mov x0,0

small_shelter_checked:
    bl setShelter
    bl getHealth
    sub x0,x0,15
    bl setHealth
    b storm_end

medium_storm:
    bl getShelter
    cmp x0,65
    b.lt lose_medium
    sub x0,x0,25
    bl setShelter
    b storm_end

lose_medium:
    sub x0,x0,25
    cmp x0,0
    b.ge medium_shelter_checked
    mov x0,0

medium_shelter_checked:
    bl setShelter
    bl getHealth
    sub x0,x0,25
    bl setHealth
    b storm_end

large_storm:
    bl getShelter
    cmp x0,85
    b.lt lose_large
    sub x0,x0,40
    bl setShelter
    b storm_end

lose_large:
    sub x0,x0,40
    cmp x0,0
    b.ge large_shelter_checked
    mov x0,0

large_shelter_checked:
    bl setShelter
    bl getHealth
    sub x0,x0,40
    bl setHealth
    b storm_end

storm_end:
    ldr x30, [sp], 16
    ret