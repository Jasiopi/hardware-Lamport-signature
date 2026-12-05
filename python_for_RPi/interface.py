import RPi.GPIO as GPIO
import time
import hashlib


def clock():
    time.sleep(0.0001)
    GPIO.output(PIN_clk_send,GPIO.HIGH)
    time.sleep(0.0001)
    GPIO.output(PIN_clk_send,GPIO.LOW)
    time.sleep(0.0001)

def clock_out():
    time.sleep(0.0001)
    GPIO.output(PIN_clk_recive,GPIO.HIGH)
    time.sleep(0.0001)
    GPIO.output(PIN_clk_recive,GPIO.LOW)

#send
PIN_enable_send=4
PIN_clk_send=17
PIN_mess=27
PIN_signal_for_next_bits=22

PIN_reset=20

#recive
PIN_enable_recive=19     #output
PIN_clk_recive=13        #output
PIN_recive=26           #input
PIN_reset_recive=6     #output
PIN_which_recive=16     #output


#send
GPIO.setmode(GPIO.BCM)
GPIO.setup(PIN_enable_send,GPIO.OUT,initial=GPIO.LOW)
GPIO.setup(PIN_clk_send,GPIO.OUT,initial=GPIO.LOW)
GPIO.setup(PIN_mess,GPIO.OUT,initial=GPIO.LOW)
GPIO.setup(PIN_reset,GPIO.OUT,initial=GPIO.LOW)
flag_send_to_fpga=True

file=open("word.txt","w")

mess=""
while flag_send_to_fpga:
    mess=str(input("write message: "))
    if len(mess)>32:
        print("message is to long")

    else:
        print("start padding")
        flag_send_to_fpga=False

file.write(mess)


hash_hex = mess.encode("utf-8")


lenght=len(hash_hex)*8
padding_mess="".join(format(b, "08b") for b in hash_hex)

padding_mess=padding_mess+'1'

while len(padding_mess)%512!=448:
    padding_mess+='0'

padding_mess=padding_mess+f'{lenght:064b}'

print(padding_mess)

#padding_mess = "111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111"


#reset fpga
GPIO.output(PIN_reset, GPIO.LOW)
GPIO.output(PIN_enable_send, GPIO.LOW)
GPIO.output(PIN_mess, GPIO.LOW)
clock()

GPIO.output(PIN_reset,GPIO.HIGH)

clock()
GPIO.output(PIN_reset,GPIO.LOW)
clock()


clock()
#start send
print("start send mess")
GPIO.output(PIN_enable_send,GPIO.HIGH)

v=0

for i in padding_mess: 
    
    time.sleep(0.0001)
    if(i=="1"):
        GPIO.output(PIN_mess,GPIO.HIGH)
    else:
        GPIO.output(PIN_mess,GPIO.LOW)

    clock()
    
    

    v=v+1
    
    #GPIO.output(PIN_clk_send,GPIO.HIGH)
    #print("mess ", i, " numebr ",v)
    time.sleep(0.0001)
    

    

clock()
clock()
GPIO.output(PIN_enable_send, GPIO.LOW)

print("transsmision word end")

file.close()

time.sleep(1)


#--------recive------------



GPIO.setmode(GPIO.BCM)

GPIO.setup(PIN_recive,GPIO.IN)

GPIO.setup(PIN_enable_recive,GPIO.OUT,initial=GPIO.LOW)
GPIO.setup(PIN_clk_recive,GPIO.OUT,initial=GPIO.LOW)
GPIO.setup(PIN_reset_recive,GPIO.OUT,initial=GPIO.LOW)
GPIO.setup(PIN_which_recive,GPIO.OUT,initial=GPIO.HIGH)



#---signature---

file=open("signature.txt","w")

GPIO.output(PIN_which_recive, GPIO.HIGH)
GPIO.output(PIN_clk_recive, GPIO.LOW)
time.sleep(0.01)
print("reset BRAM")
GPIO.output(PIN_reset_recive, GPIO.HIGH)
time.sleep(0.01)
GPIO.output(PIN_clk_recive, GPIO.HIGH)
time.sleep(0.01)
GPIO.output(PIN_reset_recive, GPIO.LOW)
time.sleep(0.01)
GPIO.output(PIN_clk_recive, GPIO.LOW)
time.sleep(0.01)
print("start recive signature")

i=512
GPIO.output(PIN_enable_recive, GPIO.HIGH)


while i>=1:
    i=i-1
    j=256
    recive=""

    while j>=1:
        j=j-1
        time.sleep(0.0001)
        GPIO.output(PIN_clk_recive, GPIO.HIGH)
        time.sleep(0.0001)
        bit=GPIO.input(PIN_recive)
        if bit:
            recive=recive+"1"
        else:
            recive=recive+"0"
        #print("number ",i,"number bit ",j,"bit ",bit)
        time.sleep(0.0001)
        GPIO.output(PIN_clk_recive, GPIO.LOW)
    file.write(str(recive[::-1])+"\n")
    #print("next value ", i, "recive ", recive[::-1])


clock_out()
GPIO.output(PIN_enable_recive, GPIO.LOW)
GPIO.output(PIN_which_recive, GPIO.LOW)
file.close()
clock_out()
print("recive signature end")

#---public_key---

file=open("public_key.txt","w")

GPIO.output(PIN_which_recive, GPIO.LOW)
GPIO.output(PIN_clk_recive, GPIO.LOW)
time.sleep(0.01)
print("reset BRAM")
GPIO.output(PIN_reset_recive, GPIO.HIGH)
time.sleep(0.01)
GPIO.output(PIN_clk_recive, GPIO.HIGH)
time.sleep(0.01)
GPIO.output(PIN_reset_recive, GPIO.LOW)
time.sleep(0.01)
GPIO.output(PIN_clk_recive, GPIO.LOW)
time.sleep(0.01)
print("start key signature")

i=512
GPIO.output(PIN_enable_recive, GPIO.HIGH)


while i>=1:
    i=i-1
    j=256
    recive=""

    while j>=1:
        j=j-1
        time.sleep(0.0001)
        GPIO.output(PIN_clk_recive, GPIO.HIGH)
        time.sleep(0.0001)
        bit=GPIO.input(PIN_recive)
        if bit:
            recive=recive+"1"
        else:
            recive=recive+"0"
        #print("number ",i,"number bit ",j,"bit ",bit)
        time.sleep(0.0001)
        GPIO.output(PIN_clk_recive, GPIO.LOW)
    file.write(str(recive[::-1])+"\n")
    #print("next value ", i, "recive ", recive[::-1])


clock_out()
GPIO.output(PIN_enable_recive, GPIO.LOW)
GPIO.output(PIN_which_recive, GPIO.LOW)
file.close()
clock_out()
print("recive key end")

time.sleep(0.01)

GPIO.output(PIN_enable_send, GPIO.LOW)
GPIO.output(PIN_clk_send, GPIO.LOW)
GPIO.output(PIN_mess, GPIO.LOW)
GPIO.output(PIN_reset, GPIO.LOW)
#GPIO.output(PIN_recive, GPIO.LOW)
GPIO.output(PIN_enable_recive, GPIO.LOW)
GPIO.output(PIN_clk_recive, GPIO.LOW)
GPIO.output(PIN_reset_recive, GPIO.LOW)

#GPIO.cleanup()
print("end")
