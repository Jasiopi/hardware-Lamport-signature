import hashlib 

sig=open("signature.txt","r", encoding="utf-8")
public=open("public_key.txt","r", encoding="utf-8")
word=open("word.txt","r", encoding="utf-8")

i=0

row_s=sig.readlines()
row_public=public.readlines()
w = word.read().rstrip("\r\n")
print(w)
l=hashlib.sha256(w.encode("utf-8")).hexdigest()
bits = bin(int(l, 16))[2:].zfill(256)
#print(bits)
print(bits[::-1])
check=[]

while i<=511:
    print(i)
    if((i+2)<512):
        r=row_s[i+2]
    bit_str=bytes(int(r[j:j+8],2) for j in range(0,len(r)-1,8))
    sha=hashlib.sha256(bit_str).hexdigest()

    
    hex_0=hex(int(row_public[i],2))[2:]
    hex_1=hex(int(row_public[i+1],2))[2:]


    print("sha: ",sha)
    print("hex_0: ",hex_0)
    print("hex_1: ",hex_1)
    print("------------------------")

    if(sha==hex_0):
        check.append(0)
    elif(sha==hex_1):
        check.append(1)
    else:
        check.append("n")

    i=i+2

print(check)