local U=require(script.Parent.UI)
local UIS=game:GetService("UserInputService")
local f,t,b=U.frame,U.text,U.button
local function guide(M,home)
 local step=M.mode
 local touch=UIS.PreferredInput==Enum.PreferredInput.Touch
 local pad=UIS.PreferredInput==Enum.PreferredInput.Gamepad
 local function finish()
  M.offered=true M.pref.introDone=true
  M.call("introDone")
  home()
 end
 local box=f(U.content,74,82,623,558,U.paper,29)
 U.stroke(box,6,U.ink) U.slashes(box,279,18,27,9,4,U.blue,15)
 local h=t(box,({"Jelajahi arena","Coba POP","Bertahan sampai akhir"})[step],33,63,557,62,43,U.ink)
 t(box,"TINY ROYALE    /    "..step.." DARI 3",32,15,280,34,18,U.teal,Enum.TextXAlignment.Left)
 for i=1,3 do f(box,365+74*(i-1),28,63,9,i<=step and 0x16AF88 or 0xCDE7E5,6) end
 local body=f(box,34,136,555,191,0xD2F5EE,20)
 local line1,line2
 if step==1 then
  U.map(body,3,0,0,555,191)
  line1=touch and "Gerakkan stik kiri. Geser kanan untuk melihat." or pad and "Stik kiri untuk jalan, stik kanan untuk melihat." or "Berjalan dengan WASD dan arahkan mouse."
  line2=touch and "Lari otomatis. Ketuk ikon mobil untuk naik." or pad and "Tekan L3 untuk lari dan RB untuk berkendara." or "Tahan Shift untuk lari. Tekan E untuk naik kendaraan."
 elseif step==2 then
  local label=t(body,"Ketuk benih ini",0,139,555,39,22,U.teal)
  local bubble=b(body,"",211,11,133,126,0x96EFD9,function() end)
  bubble.Name="BenihLatihan"
  bubble.UICorner.CornerRadius=UDim.new(1,0)
  U.view(bubble,1,2,10,4,113)
  bubble.Activated:Once(function()
   U.sfx("cast",1,1) bubble.Visible=false
   label.Text="Kena! Cari POP BENIH di arena."
   U.view(body,3,3,220,5,113)
   U.sfx("pickup")
  end)
  line1=touch and "Tahan tombol kuning dan geser untuk POP." or pad and "Tahan RT untuk POP. Gunakan LT untuk fokus." or "Tahan F atau klik kiri untuk POP. Tahan Z atau klik kanan untuk zoom."
  line2="POP benih hijau untuk mengisi Album dan mendapat koin."
 else
  for i=1,3 do
   U.view(body,({2,1,4})[i],i,(i-1)*175+33,4,139)
  end
  t(body,"Zona mengecil selama ronde",0,141,555,40,23,U.teal)
  line1="Ikuti petunjuk zona. Ambil tanda plus untuk pulih."
  line2="Bertahan paling lama untuk menang. Koin bisa dipakai di Album."
 end
 for i,str in {line1,line2} do
  local msg=t(box,str,23,334+(i-1)*45,577,44,i==1 and 23 or 21,i==1 and U.ink or U.muted)
  msg.TextWrapped=true
 end
 b(box,"Lewati",35,455,142,68,0xE4EFF0,finish,22)
 if step>1 then b(box,"Kembali",189,455,155,68,0xC6F2EB,function() M.draw("tutorial",step-1) end,22) end
 local nextButton=b(box,step==3 and "Siap main" or "Lanjut",step==1 and 193 or 359,455,step==1 and 396 or 229,68,U.gold,function()
  if step==3 then finish() else M.draw("tutorial",step+1) end
 end,26)
 if pad then game:GetService("GuiService").SelectedObject=nextButton end
end
return guide
