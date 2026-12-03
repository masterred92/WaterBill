package.path = "tests/?.lua;" .. package.path
local W=require("mock_wow"); W.install()
local ns=W.loadAddon(".", "WaterBill")
W.fire("PLAYER_LOGIN")
local WB=ns.WB
local prices={}
ns.Hub.RegisterPrices("PriceLog",function(id)return prices[id] end)
W.items = { [8079] = {name="Conjured Crystal Water",sellPrice=0} }
W.bags = {[0]={[1]={8079,35}}}
GetRealZoneText=function() return "Orgrimmar" end
GetSubZoneText=function() return "The Drag" end
C_Map={GetBestMapForUnit=function() return 1454 end}
W.ahOpen=true; W.deposit=30; W.fire("AUCTION_HOUSE_SHOW"); W.advance(0.3)
local function verify(rec,label)
 prices[8079]=rec
 W.fire("BAG_UPDATE_DELAYED")
 local v=WB.stacks[1].verdict
 W.check(v~="LIST" and v~="DRINK",label .. " actual=" .. tostring(v))
end
verify({p=40,t=W.now-86400*5,market="faction"},"stale pricing must not drive listing")
verify({p=40,t=W.now+60,market="faction"},"future pricing must not drive listing")
verify({p=40,t=W.now,market="legacy"},"legacy pricing must not drive listing")
verify({p=40,t=W.now,market="neutral"},"wrong house pricing must not drive listing")
verify({p=-100,t=W.now,market="faction"},"negative pricing must not drive drink")
W.done("WaterBill issue repro")
