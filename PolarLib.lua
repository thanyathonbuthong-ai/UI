--[[
    PolarLib  --  UI Library (extracted 1:1 from the "shitaro.lol" script)
    Usage:
        local Lib = loadstring(readfile("PolarLib.lua"))()   -- or loadstring(game:HttpGet(url))()
        local Win = Lib:window({ title = "..", script = "..", folder = "..", key = "Insert" })
    See Example.lua for a full demo.
]]

local U = {
	[2] = table.move,
	[25] = table.pack,
	ds = function(self, target, offset, ...)
		local packed = self[25](...)
		self[2](packed, 1, packed.n, offset + 1, target)
	end,
}

return (function()
				local function R(_)
					return cloneref(game:GetService(_));
				end;
				local _,N=R("Players"),R("RunService");
				local h=R("UserInputService");
				local F=R("TweenService");
				local t=R("HttpService");
				local f=R("GuiService");
				local l=R("ReplicatedStorage");
				local g=R("Lighting");
				local u=R("Stats");
				local s,C,z,q,r,x,G,a,m=_.LocalPlayer,N,h,F,t,f,l,g,u;
				local N=s;
				local h=Color3.fromRGB;
				local F=Color3.fromHSV;
				local t=Color3.new;
				local f=UDim2.new;
				local l=UDim2.fromOffset;
				local g=UDim2.fromScale;
				local u=UDim.new;
				local s=Vector2.new;
				local c=ColorSequence.new;
				local n=ColorSequenceKeypoint.new;
				local O=NumberSequence.new;
				local j=NumberSequenceKeypoint.new;
				local E=math.clamp;
				local P=math.floor;
				local T=math.max;
				local Y=math.min;
				local v=math.abs;
				local Z=string.format;
				local L=string.sub;
				local o=string.upper;
				local X=string.lower;
				local Q=string.gsub;
				local S=string.match;
				local A=string.find;
				local J=table.find;
				local y=table.remove;
				local e=table.clear;
				local M=table.concat;
				local I=table.sort;
				local i=table.clone;
				local k=task.spawn;
				local B=task.delay;
				local d=task.defer;
				local b=Enum.TextXAlignment;
				local p=Enum.AutomaticSize.X;
				local D=Enum.AutomaticSize.Y;
				local V=Enum.AutomaticSize.XY;
				local W=Enum.AutomaticSize.None;
				local H=Enum.HorizontalAlignment;
				local w=Enum.VerticalAlignment;
				local UQ=Enum.TextTruncate.AtEnd;
				local KQ=Enum.UserInputType.MouseButton1;
				local RQ=Enum.UserInputType.MouseButton2;
				local _Q=Enum.UserInputType.MouseButton3;
				local NQ=Enum.UserInputType.MouseMovement;
				local hQ=Enum.UserInputType.Touch;
				local FQ=Enum.UserInputState.End;
				local tQ=Enum.KeyCode.Unknown;
				local fQ=Enum.PlaybackState.Completed;
				local lQ=Enum.EasingStyle.Quint;
				local gQ=Enum.EasingStyle.Quad;
				local uQ=Enum.EasingStyle.Sine;
				local sQ=t(1,1,1);
				local CQ=t(0,0,0);
				local zQ,qQ,rQ,xQ=getgenv(),base64encode,base64decode,{};
				xQ.__index=xQ;
				xQ.new=function()
					return setmetatable({},xQ);
				end;
				xQ.add=function(GQ,aQ)
					GQ[#GQ+1]=aQ;
					return aQ;
				end;
				xQ.clean=function(GQ)
					for aQ=#GQ,1,-1 do 
						local mQ=GQ[aQ];
						GQ[aQ]=nil;
						aQ=typeof(mQ);
						if aQ=="RBXScriptConnection"then 
							mQ:Disconnect();
						elseif aQ=="Instance"then 
							mQ:Destroy();
						elseif aQ=="function"then 
							pcall(mQ);
						elseif aQ=="thread"then 
							pcall(task.cancel,mQ);
						elseif aQ=="table"then 
							if type(mQ.destroy)=="function"then 
								mQ:destroy();
							elseif type(mQ.clean)=="function"then 
								mQ:clean();
							end;
						end;
					end;
				end;
				local function GQ(aQ,mQ,cQ)
					local nQ=aQ:Connect(mQ);
					if cQ then 
						cQ[#cQ+1]=nQ;
					end;
					return nQ;
				end;
				local function aQ(mQ)
					local cQ,nQ=pcall(r.JSONEncode,r,mQ);
					return cQ and nQ or nil;
				end;
				local function mQ(cQ)
					if type(cQ)~="string"then 
						return nil;
					elseif cQ==""then 
						return nil;
					end;
					local nQ,OQ=pcall(r.JSONDecode,r,cQ);
					if nQ then 
						if type(OQ)=="table"then 
							return OQ;
						end;
					end;
					return nil;
				end;
				local cQ={dir=function(nQ)
					local OQ,jQ=pcall(isfolder,nQ);
					if OQ then 
						if not(jQ)then 
							pcall(makefolder,nQ);
						end;
					end;
				end,has=function(nQ)
					local OQ,jQ=pcall(isfile,nQ);
					return OQ and jQ==true;
				end};
				cQ.read=function(nQ)
					if cQ.has(nQ)then 
						local OQ,jQ=pcall(readfile,nQ);
						if OQ then 
							return jQ;
						end;
					end;
					return nil;
				end;
				cQ.write=function(nQ,OQ)
					return(pcall(writefile,nQ,OQ));
				end;
				cQ.del=function(nQ)
					if cQ.has(nQ)then 
						pcall(delfile,nQ);
					end;
				end;
				cQ.list=function(nQ)
					local OQ,jQ=pcall(isfolder,nQ);
					if OQ then 
						if jQ then 
							local OQ,jQ=pcall(listfiles,nQ);
							if OQ then 
								if type(jQ)=="table"then 
									return jQ;
								end;
							end;
						end;
					end;
					return{};
				end;
				local nQ,OQ;
				do 
				local function jQ(EQ)
					local PQ,TQ=pcall(request,{Url=EQ,Method="GET"});
					if PQ then 
						if type(TQ)=="table"then 
							if TQ.StatusCode==200 then 
								if type(TQ.Body)=="string"then 
									return TQ.Body;
								end;
							end;
						end;
					end;
					return nil;
				end;
				nQ=function(EQ)
					local PQ,TQ=pcall(getcustomasset,EQ);
					if PQ then 
						if type(TQ)=="string"then 
							return TQ;
						end;
					end;
					return nil;
				end;
				local function EQ(PQ,TQ,YQ)
					if not(cQ.has(PQ))then 
						local vQ=jQ(TQ);
						if vQ then 
							if#vQ<(YQ or 1)then 
								return nil;
							elseif not(cQ.write(PQ,vQ))then 
								return nil;
							end;
						else 
							return nil;
						end;
					end;
					return nQ(PQ);
				end;
				OQ=EQ;end;
			local jQ,EQ={};
				do 
				local PQ=bit32.band;
				local TQ=bit32.bxor;
				local YQ=bit32.rshift;
				local vQ=buffer.create;
				local ZQ=buffer.writeu8;
				local LQ=buffer.readu8;
				local oQ=buffer.copy;
				local XQ=buffer.tostring;
				local QQ=math.exp;
				local SQ=math.sqrt;
				local AQ,JQ=string.byte,{};
				for yQ=0,255,1 do 
					R=yQ;
					for eQ=1,8,1 do 
						R=if PQ(R,1)==1 then TQ(3988292384,YQ(R,1))else YQ(R,1);
					end;
					JQ[yQ]=R;
				end;
				local function yQ(eQ,MQ,IQ)
					local iQ=4294967295;
					for kQ=MQ,MQ+IQ-1,1 do 
						iQ=TQ(JQ[PQ(TQ(iQ,LQ(eQ,kQ)),255)],YQ(iQ,8));
					end;
					return TQ(iQ,4294967295);
				end;
				local function JQ(eQ,MQ,IQ)
					ZQ(eQ,MQ,PQ(YQ(IQ,24),255));
					ZQ(eQ,MQ+1,PQ(YQ(IQ,16),255));
					ZQ(eQ,MQ+2,PQ(YQ(IQ,8),255));
					ZQ(eQ,MQ+3,PQ(IQ,255));
				end;
				local eQ={137,80,78,71,13,10,26,10};
				local function MQ(IQ,iQ,kQ)
					local BQ=IQ*4+1;
					local dQ=BQ*iQ;
					local bQ=vQ(dQ);
					for pQ=0,iQ-1,1 do 
						local DQ=pQ*BQ;
						ZQ(bQ,DQ,0);
						for BQ=0,IQ-1,1 do 
							local VQ,WQ,HQ,wQ=kQ(BQ,pQ);
							local pQ=DQ+1+BQ*4;
							ZQ(bQ,pQ,VQ);
							ZQ(bQ,pQ+1,WQ);
							ZQ(bQ,pQ+2,HQ);
							ZQ(bQ,pQ+3,wQ);
						end;
					end;
					local BQ=math.ceil(dQ/65535);
					kQ=2+dQ+BQ*5+4;
					local pQ=vQ(45+kQ+12);
					for vQ=1,8,1 do 
						ZQ(pQ,vQ-1,eQ[vQ]);
					end;
					local vQ=8;
					local function eQ(DQ,VQ,WQ)
						JQ(pQ,vQ,VQ);
						for HQ=1,4,1 do 
							ZQ(pQ,vQ+3+HQ,AQ(DQ,HQ));
						end;
						WQ(vQ+8);
						JQ(pQ,vQ+8+VQ,yQ(pQ,vQ+4,VQ+4));
						DQ=vQ;
						vQ=DQ+(12+VQ);
					end;
					eQ("IHDR",13,function(vQ)
						JQ(pQ,vQ,IQ);
						JQ(pQ,vQ+4,iQ);
						ZQ(pQ,vQ+8,8);
						ZQ(pQ,vQ+9,6);
						ZQ(pQ,vQ+10,0);
						ZQ(pQ,vQ+11,0);
						ZQ(pQ,vQ+12,0);
					end);
					eQ("IDAT",kQ,function(vQ)
						ZQ(pQ,vQ,120);
						ZQ(pQ,vQ+1,1);
						local AQ,yQ,IQ=vQ+2,1,0;
						for iQ=0,BQ-1,1 do 
							vQ=iQ*65535;
							local kQ=Y(65535,dQ-vQ);
							local dQ=TQ(kQ,65535);
							ZQ(pQ,AQ,iQ==BQ-1 and 1 or 0);
							ZQ(pQ,AQ+1,PQ(kQ,255));
							ZQ(pQ,AQ+2,YQ(kQ,8));
							ZQ(pQ,AQ+3,PQ(dQ,255));
							ZQ(pQ,AQ+4,YQ(dQ,8));
							oQ(pQ,AQ+5,bQ,vQ,kQ);
							for PQ=vQ,vQ+kQ-1,1 do 
								yQ=(yQ+LQ(bQ,PQ))%65521;
								IQ=(IQ+yQ)%65521;
							end;
							AQ=AQ+(5+kQ);
						end;
						JQ(pQ,AQ,IQ*65536+yQ);
					end);
					eQ("IEND",0,function()
					end);
					return XQ(pQ);
				end;
				local function PQ(TQ,YQ,vQ,ZQ,LQ)
					local oQ,XQ=v(TQ)-vQ+LQ,v(YQ)-ZQ+LQ;
					TQ,ZQ=T(oQ,0),T(XQ,0);
					return SQ(TQ*TQ+ZQ*ZQ)+Y(T(oQ,XQ),0)-LQ;
				end;
				local function TQ(YQ,vQ,ZQ,LQ,oQ,XQ,SQ)
					return{w=YQ,h=vQ,v=2,px=function(AQ,JQ)
						local yQ=PQ(AQ+0.5-YQ/2,JQ+0.5-vQ/2,ZQ,LQ,oQ);
						if yQ<=-1.25 then 
							return 0,0,0,0;
						elseif yQ>=XQ then 
							return 0,0,0,0;
						end;
						AQ,JQ=1-T(yQ,0)/XQ,yQ<0 and(yQ+1.25)/1.25 or 1;
						return 0,0,0,P(255*SQ*AQ*AQ*JQ+0.5);
					end};
				end;
				local YQ={};
				YQ.pshadow=TQ(63,61,17.5,16.5,16.5,14,0.42);
				YQ.bshadow=TQ(52,52,12,12,10,14,0.42);
				YQ.shadow={w=96,h=96,px=function(TQ,vQ)
					local ZQ=PQ(TQ+0.5-48,vQ+0.5-48,20,20,12);
					if ZQ<=0 then 
						return 0,0,0,0;
					end;
					return 0,0,0,P(127.5*QQ(-3.4*ZQ/28)+0.5);
				end};
				YQ.checker={w=2,h=2,px=function(PQ,TQ)
					local vQ=(PQ+TQ)%2==0 and 206 or 146;
					return vQ,vQ,vQ,255;
				end};
				local function PQ(TQ)
					for vQ,ZQ in next,YQ,nil do 
						local YQ=TQ.."/"..vQ.."_v"..(ZQ.v or 1)..".png";
						if not(cQ.has(YQ))then 
							local TQ,LQ=pcall(MQ,ZQ.w,ZQ.h,ZQ.px);
							if TQ then 
								cQ.write(YQ,LQ);
							end;
						end;
						jQ[vQ]=nQ(YQ);
					end;
				end;
				EQ=PQ;end;
			local function PQ(TQ,YQ)
					local vQ=Z("#%02x%02x%02x",P(TQ.R*255+0.5),P(TQ.G*255+0.5),P(TQ.B*255+0.5));
					return if YQ then vQ..Z("%02x",P(YQ*255+0.5))else vQ;
				end;
				local function TQ(YQ)
					if type(YQ)~="string"then 
						return nil;
					end;
					YQ=Q(YQ,"[^%x]","");
					local vQ=#YQ;
					if vQ~=6 then 
						if vQ~=8 then 
							return nil;
						end;
					end;
					return h(tonumber(L(YQ,1,2),16),tonumber(L(YQ,3,4),16),(tonumber(L(YQ,5,6),16))),vQ==8 and tonumber(L(YQ,7,8),16)/255 or 1;
				end;
				local YQ,vQ;
				do 
				local function ZQ(LQ)
					return(Q(Q(Q(tostring(LQ),"&","&amp;"),"<","&lt;"),">","&gt;"));
				end;
				local function LQ(oQ,XQ)
					return(Q(ZQ(oQ),"{(.-)}",function(ZQ)
						return Z("<font color=\"%s\">%s</font>",PQ(XQ),ZQ);
					end));
				end;
				local ZQ={Insert="INS",Delete="DEL",Home="HOME",End="END",PageUp="PGUP",PageDown="PGDN",LeftShift="LSHIFT",RightShift="RSHIFT",LeftControl="LCTRL",RightControl="RCTRL",LeftAlt="LALT",RightAlt="RALT",LeftSuper="LWIN",RightSuper="RWIN",CapsLock="CAPS",Backspace="BKSP",Return="ENTER",Space="SPACE",Tab="TAB",Escape="ESC",MouseButton1="M1",MouseButton2="M2",MouseButton3="M3",Zero="0",One="1",Two="2",Three="3",Four="4",Five="5",Six="6",Seven="7",Eight="8",Nine="9",Backquote="`",Minus="-",Equals="=",LeftBracket="[",RightBracket="]",BackSlash="\\",Semicolon=";",Quote="'",Comma=",",Period=".",Slash="/",Up="UP",Down="DOWN",Left="LEFT",Right="RIGHT"};
				local function oQ(XQ)
					if not(XQ)then 
						return nil;
					end;
					local QQ=ZQ[XQ];
					if QQ then 
						return QQ;
					end;
					QQ=S(XQ,"^Keypad(.+)$");
					if QQ then 
						return"NUM"..(ZQ[QQ]or o(QQ));
					end;
					return o(XQ);
				end;
				YQ,vQ=LQ,oQ;end;
			local function o(ZQ)
					if ZQ.KeyCode~=tQ then 
						return ZQ.KeyCode.Name;
					end;
					local tQ=ZQ.UserInputType;
					if tQ==KQ then 
						return tQ.Name;
					elseif tQ==RQ then 
						return tQ.Name;
					elseif tQ==_Q then 
						return tQ.Name;
					end;
					return nil;
				end;
				local tQ={};
				tQ.win=h(12,12,14);
				tQ.bg=h(7,7,9);
				tQ.pop=h(19,19,23);
				tQ.hud=h(12,12,15);
				tQ.txt=h(230,230,236);
				tQ.sub=h(170,170,178);
				tQ.dim=h(112,112,122);
				tQ.faint=h(68,68,76);
				tQ.knob=h(146,146,154);
				tQ.acc=h(200,148,232);
				tQ.ink=h(22,14,28);
				tQ.ok=h(128,214,156);
				tQ.bad=h(255,112,118);
				tQ.warn=h(255,198,96);
				local ZQ,LQ,oQ={card=0.958,edge=0.935,sep=0.955,hov=0.972,ctl=0.952,ctle=0.925,ctlh=0.932,trk=0.885,line=0.94,tab=0.925,sel=0.952,phov=0.962,psel=0.945,pfil=0.955};
				do 
				local XQ=Enum.FontWeight;
				LQ={};
				LQ.r=Font.new("rbxasset://fonts/families/BuilderSans.json",XQ.Regular);
				LQ.m=Font.new("rbxasset://fonts/families/BuilderSans.json",XQ.Medium);
				LQ.s=Font.new("rbxasset://fonts/families/BuilderSans.json",XQ.SemiBold);
				LQ.b=Font.new("rbxasset://fonts/families/BuilderSans.json",XQ.Bold);
				LQ.h=Font.new("rbxasset://fonts/families/Montserrat.json",XQ.Bold);
				local QQ,SQ={geist={"geist/v5/gyBhhwUxId8gMGYQMKR3pzfaWI_RnOM4nQ.ttf","geist/v5/gyBhhwUxId8gMGYQMKR3pzfaWI_RruM4nQ.ttf","geist/v5/gyBhhwUxId8gMGYQMKR3pzfaWI_RQuQ4nQ.ttf","geist/v5/gyBhhwUxId8gMGYQMKR3pzfaWI_Re-Q4nQ.ttf"},onest={"onest/v11/gNMZW3F-SZuj7zOT0IfSjTS16cPh9R-Zsg.ttf","onest/v11/gNMZW3F-SZuj7zOT0IfSjTS16cPhxx-Zsg.ttf","onest/v11/gNMZW3F-SZuj7zOT0IfSjTS16cPhKxiZsg.ttf","onest/v11/gNMZW3F-SZuj7zOT0IfSjTS16cPhEhiZsg.ttf"},inter={"inter/v20/UcCO3FwrK3iLTeHuS_nVMrMxCp50SjIw2boKoduKmMEVuLyfMZg.ttf","inter/v20/UcCO3FwrK3iLTeHuS_nVMrMxCp50SjIw2boKoduKmMEVuI6fMZg.ttf","inter/v20/UcCO3FwrK3iLTeHuS_nVMrMxCp50SjIw2boKoduKmMEVuGKYMZg.ttf","inter/v20/UcCO3FwrK3iLTeHuS_nVMrMxCp50SjIw2boKoduKmMEVuFuYMZg.ttf"}},{{400,"Regular"},{500,"Medium"},{600,"SemiBold"},{700,"Bold"}};
				local function AQ(JQ,yQ)
					yQ=QQ[yQ]and yQ or"geist";
					local eQ,MQ=QQ[yQ],table.create(4);
					for QQ=1,4,1 do 
						local IQ=SQ[QQ];
						local SQ=OQ(JQ.."/"..yQ.."-"..IQ[1]..".ttf","https://fonts.gstatic.com/s/"..eQ[QQ],20000);
						if not(SQ)then 
							return false;
						end;
						MQ[QQ]={name=IQ[2],weight=IQ[1],style="normal",assetId=SQ};
					end;
					local QQ,SQ=JQ.."/"..yQ..".json",aQ({name=yQ,faces=MQ});
					if SQ then 
						if not(cQ.write(QQ,SQ))then 
							return false;
						end;
					else 
						return false;
					end;
					SQ=nQ(QQ);
					if not SQ then 
						return false;
					end;
					LQ.r,LQ.m,LQ.s,LQ.b=Font.new(SQ,XQ.Regular),Font.new(SQ,XQ.Medium),Font.new(SQ,XQ.SemiBold),Font.new(SQ,XQ.Bold);
					return true;
				end;
				oQ=AQ;end;
			local nQ={logo=106124864132557,code=106124864132557,aim=80648116191645,crosshair=83752373575368,target=121091323240554,dot=122878673716704,trigger=81854854241463,zap=109718589733073,eye=127234874352422,view=127234874352422,players=119713822992150,users=85332511060401,user=114567720540659,chams=132705178126217,world=75025349205767,globe=125685532120024,move=80792036653047,misc=133109875194066,skins=127369887384101,spray=97652569554326,bug=75649814233484,map=131325044235094,configs=97828544806816,folder=77937190465422,settings=106205298246017,cog=123222732420633,sliders=125396339381135,gear=109485777305919,save=122894934359450,chevron=71457658246709,right=101007429951147,dots=95127553964880,check=86817768619372,x=116396312853810,keyboard=121978468376124,plus=101123124881873,pencil=113132794872298,trash=126010725826757,refresh=106497040962250,load=109698732019071,copy=116378866141355,import=87776530532335,clock=136533241128438,wifi=104941258142372,layers=114499998778667,grip=128492050787735,bomb=85112456002145,shield=106509993556171,sparkles=105634041692696,sun=139232691165198,bell=84691420588185,gamepad=99293705721130,flag=121835250831612,feather=103991922506350,ram=82464660673318,cpu=105237370909681,skull=101060850237115,camera=114084146151777,volume=129861259578431,message=86432989388834,power=89331085993646};
				local function XQ(QQ)
					if QQ==nil then 
						return"";
					end;
					local SQ=nQ[QQ];
					if SQ then 
						return"rbxassetid://"..SQ;
					end;
					if type(QQ)=="number"then 
						return"rbxassetid://"..QQ;
					end;
					return tostring(QQ);
				end;
				local QQ;
				do 
				local SQ={Frame={BorderSizePixel=0,BackgroundTransparency=1},CanvasGroup={BorderSizePixel=0,BackgroundTransparency=1}};
				SQ.ScrollingFrame={BorderSizePixel=0,BackgroundTransparency=1,ScrollBarThickness=0,ScrollBarImageColor3=sQ,ScrollBarImageTransparency=1,CanvasSize=f(0,0,0,0),AutomaticCanvasSize=D,ScrollingDirection=Enum.ScrollingDirection.Y,ElasticBehavior=Enum.ElasticBehavior.Never};
				SQ.TextLabel={BorderSizePixel=0,BackgroundTransparency=1,TextXAlignment=b.Left,TextSize=14,Text="",AutoLocalize=false};
				SQ.TextButton={BorderSizePixel=0,BackgroundTransparency=1,AutoButtonColor=false,Text="",TextSize=14,AutoLocalize=false};
				SQ.TextBox={BorderSizePixel=0,BackgroundTransparency=1,ClearTextOnFocus=false,TextXAlignment=b.Left,TextSize=14,Text="",AutoLocalize=false};
				SQ.ImageLabel={BorderSizePixel=0,BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit};
				SQ.ImageButton={BorderSizePixel=0,BackgroundTransparency=1,AutoButtonColor=false,ScaleType=Enum.ScaleType.Fit};
				local AQ={TextLabel=true,TextButton=true,TextBox=true};
				local function JQ(yQ,eQ,MQ)
					local IQ,iQ=Instance.new(yQ),SQ[yQ];
					if iQ then 
						for SQ,kQ in next,iQ,nil do 
							IQ[SQ]=kQ;
						end;
					end;
					if AQ[yQ]then 
						IQ.FontFace=LQ.s;
						IQ.TextColor3=tQ.txt;
					end;
					iQ=nil;
					if eQ then 
						for SQ,AQ in next,eQ,nil do 
							if SQ=="Parent"then 
								iQ=AQ;
							else 
								IQ[SQ]=AQ;
							end;
						end;
					else 
					end;
					if MQ then 
						for SQ,AQ in next,MQ,nil do 
							IQ[SQ]=tQ[AQ];
							IQ:SetAttribute("t_"..SQ,AQ);
						end;
					end;
					if iQ then 
						IQ.Parent=iQ;
					end;
					return IQ;
				end;
				QQ=JQ;end;
			local function SQ(AQ,JQ)
					return QQ("UICorner",{CornerRadius=u(0,JQ or 6),Parent=AQ});
				end;
				local function AQ(JQ)
					return QQ("UICorner",{CornerRadius=u(1,0),Parent=JQ});
				end;
				local JQ,yQ;
				do 
				_,R=setmetatable,{__mode="k"};
				local eQ,MQ=_({},R),1;
				local function IQ(iQ,kQ,BQ)
					local dQ=QQ("UIStroke",{Color=BQ or sQ,Transparency=kQ or ZQ.edge,Thickness=MQ,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Parent=iQ});
					eQ[dQ]=true;
					return dQ;
				end;
				local function iQ(kQ,BQ)
					MQ=kQ<1 and 1/kQ or 1;
					for kQ in next,eQ,nil do 
						if kQ.Parent then 
							kQ.Thickness=BQ and kQ:IsDescendantOf(BQ)and MQ or 1;
						else 
							eQ[kQ]=nil;
						end;
					end;
				end;
				JQ,yQ=IQ,iQ;end;
			local function eQ(MQ,IQ,iQ,kQ,BQ)
					return QQ("UIPadding",{PaddingLeft=u(0,IQ or 0),PaddingRight=u(0,iQ or 0),PaddingTop=u(0,kQ or 0),PaddingBottom=u(0,BQ or 0),Parent=MQ});
				end;
				local function MQ(IQ,iQ,kQ)
					return QQ("UIListLayout",{SortOrder=Enum.SortOrder.LayoutOrder,Padding=u(0,iQ or 0),HorizontalAlignment=kQ or H.Left,Parent=IQ});
				end;
				local function IQ(iQ,kQ,BQ)
					return QQ("UIListLayout",{SortOrder=Enum.SortOrder.LayoutOrder,FillDirection=Enum.FillDirection.Horizontal,Padding=u(0,kQ or 0),HorizontalAlignment=BQ or H.Left,VerticalAlignment=w.Center,Parent=iQ});
				end;
				local w;
				do 
				local iQ={};
				local function kQ(BQ,dQ,bQ,pQ,DQ)
					bQ,pQ,DQ=bQ or 0.16,pQ or lQ,DQ or 0;
					local lQ=pQ.Name..bQ..":"..DQ;
					local VQ=iQ[lQ];
					if VQ then 
					else 
						VQ=TweenInfo.new(bQ,pQ,Enum.EasingDirection.Out,0,false,DQ);
						iQ[lQ]=VQ;
					end;
					lQ=q:Create(BQ,VQ,dQ);
					lQ:Play();
					return lQ;
				end;
				w=kQ;end;
			local function lQ(iQ,kQ)
					local BQ,dQ=iQ.AbsolutePosition,iQ.AbsoluteSize;
					return kQ.X>=BQ.X and kQ.Y>=BQ.Y and kQ.X<=BQ.X+dQ.X and kQ.Y<=BQ.Y+dQ.Y;
				end;
				local iQ,kQ={flags={},els={},fl={},profs={},dir="polar",thm=tQ,fnt=LQ,ico=nQ,ver="1.0.0"},{};
				kQ.md=xQ.new();
				kQ.pops={};
				kQ.bmap={};
				kQ.drag={};
				kQ.open=false;
				kQ.dead=false;
				kQ.live=false;
				kQ.fn=0;
				kQ.unl={};
				kQ.bgt=0.08;
				kQ.blur=true;
				_,R=setmetatable,{__mode="k"};
				kQ.hbg=_({},R);
				local function nQ()
					local BQ=kQ.us;
					return BQ and BQ.Scale or 1;
				end;
				local function BQ()
					local dQ=kQ.tp;
					if dQ then 
						return dQ;
					end;
					local dQ,bQ=z:GetMouseLocation(),kQ.probe;
					if bQ then 
						return dQ+bQ.AbsolutePosition;
					end;
					return dQ;
				end;
				local function dQ(bQ)
					local pQ=bQ.Position;
					return s(pQ.X,pQ.Y);
				end;
				local function bQ(pQ)
					return pQ==KQ or pQ==hQ;
				end;
				local pQ,DQ,VQ,WQ;
				local function HQ(wQ,Ui,Ki,Ri)
					local _i=kQ.drag;
					_i.mv=wQ;
					_i.up=Ui;
					_i.own=Ki;
					_i.ti=Ri and Ri.UserInputType==hQ and Ri or nil;
				end;
				local function wQ(Ui)
					local Ki=kQ.drag;
					local Ri=Ki.up;
					Ki.mv=nil;
					Ki.up=nil;
					Ki.own=nil;
					Ki.ti=nil;
					if Ri then 
						Ri(Ui);
					end;
				end;
				_,R=setmetatable,{__mode="k"};
				local Ui=_({},R);
				local Ki,Ri;
				do 
				local function _i(Ni,hi)
					local Fi=kQ.pops;
					local ti=Ni and J(Fi,Ni)or 0;
					for Ni=#Fi,ti+1,-1 do 
						if lQ(Fi[Ni].frame,hi)then 
							return true;
						end;
					end;
					return false;
				end;
				local function Ni(hi,Fi)
					local ti,fi=hi.o,hi.p;
					if ti.Parent==nil then 
						hi.i=false;
						Ui[hi]=nil;
					end;
					local li=hi.i and kQ.open and(fi==nil or fi.isopen==true)and lQ(ti,Fi)and not _i(fi,Fi);
					if li~=hi.s then 
						hi.s=li;
						if li then 
							hi.on();
						else 
							hi.off();
						end;
					end;
				end;
				local function _i()
					if next(Ui)==nil then 
						return;
					end;
					local hi=BQ();
					for Fi in next,Ui,nil do 
						Ni(Fi,hi);
					end;
				end;
				local function hi(Fi,ti,fi,li)
					local gi={o=Fi,p=ti,on=fi,off=li,i=false,s=false};
					GQ(Fi.MouseEnter,function()
						gi.i=true;
						Ui[gi]=true;
						Ni(gi,BQ());
					end);
					GQ(Fi.MouseLeave,function()
						gi.i=false;
						Ui[gi]=nil;
						Ni(gi,BQ());
					end);
					return gi;
				end;
				Ki,Ri=_i,hi;end;
			local function _i(Ni,hi,Fi,ti,fi,li)
					return Ri(Ni,hi,function()
						w(Ni,{[Fi]=fi},li or 0.12);
					end,function()
						w(Ni,{[Fi]=ti},li or 0.12);
					end);
				end;
				local function Ni(hi,Fi)
					GQ(hi.InputBegan,function(hi)
						if hi.UserInputType~=hQ then 
							return;
						end;
						local ti=hi.Position;
						B(0.5,function()
							if hi.UserInputState~=FQ then 
								if(hi.Position-ti).Magnitude<10 then 
									if not(kQ.dead)then 
										Fi(hi);
									end;
								end;
							end;
						end);
					end);
				end;
				local function FQ(hi)
					return QQ("TextButton",{Size=g(1,1),ZIndex=0,Parent=hi});
				end;
				local function hi(Fi,ti,fi)
					if not(jQ.shadow)then 
						return nil;
					end;
					local li=(ti or 12)/12;
					ti=P(28*li+0.5);
					return QQ("ImageLabel",{Image=jQ.shadow,ScaleType=Enum.ScaleType.Slice,SliceCenter=Rect.new(40,40,56,56),SliceScale=li,ImageTransparency=fi or 0,Position=l(-ti,-ti),Size=f(1,ti*2,1,ti*2),ZIndex=0,Parent=Fi});
				end;
				local function Fi()
					return kQ.live==true and kQ.open and kQ.ft==nil and not kQ.dead;
				end;
				_,R=setmetatable,{__mode="k"};
				local ti=_({},R);
				local fi;
				do 
				local li=Enum.EasingStyle.Cubic;
				local function gi(ui,si,Ci,zi,qi,ri)
					local xi,Gi=ti[ui];
					if xi then 
						Gi=xi;
					else 
						if qi and kQ.live and not kQ.dead or Fi()then 
							if not(ui.Parent)then 
								ui.Visible=si;
								if ri then 
									ri();
								end;
								return;
							end;
						else 
							ui.Visible=si;
							if ri then 
								ri();
							end;
							return;
						end;
						if not si and not ui.Visible then 
							if ri then 
								ri();
							end;
							return;
						end;
						local ai,mi=ui.AutomaticSize,ui.Size;
						local ci,ni,Oi,ji=ai==p or ai==V,ai==D or ai==V,qi and 20 or 0,ui.AnchorPoint;
						xi={};
						xi.p=ui.Parent;
						xi.pos=ui.Position;
						xi.ap=ji;
						xi.sz=mi;
						xi.n=0;
						xi.m=Oi;
						xi.d=l(Oi*(2*ji.X-1),Oi*(2*ji.Y-1));
						xi.g=QQ("CanvasGroup",{Position=xi.pos+xi.d,AnchorPoint=ji,Size=mi+l(Oi*2,Oi*2),AutomaticSize=ai,LayoutOrder=ui.LayoutOrder,ZIndex=ui.ZIndex,GroupTransparency=si and 1 or 0,Parent=xi.p});
						if Oi>0 then 
							eQ(xi.g,Oi,Oi,Oi,Oi);
						end;
						ti[ui]=xi;
						ui.Parent=xi.g;
						ui.AnchorPoint=s(0,0);
						ui.Position=l(0,0);
						ui.Size=f(ci and 0 or 1,ci and mi.X.Offset or 0,ni and 0 or 1,ni and mi.Y.Offset or 0);
						Gi=xi;
					end;
					Gi.n=Gi.n+1;
					local qi=Gi.n;
					if si then 
						ui.Visible=true;
					end;
					Gi.g.Interactable=si;
					local xi,ai,mi,ci,ni=Gi.g,{GroupTransparency=si and 0 or 1},Ci or 0.2,si and gQ or li,function(li)
						if li~=fQ then 
							return;
						elseif Gi.n~=qi then 
							return;
						elseif ti[ui]~=Gi then 
							return;
						end;
						ti[ui]=nil;
						if not(si)then 
							ui.Visible=false;
						end;
						pcall(function()
							ui.Parent=Gi.p;
							ui.Position,ui.AnchorPoint,ui.Size=Gi.pos,Gi.ap,Gi.sz;
						end);
						Gi.g:Destroy();
						if ri then 
							ri();
						end;
					end;
					w(xi,ai,mi,ci,si and zi or nil).Completed:Once(ni);
				end;
				fi=gi;end;
			local function li(gi)
					local ui=ti[gi];
					if ui then 
						ti[gi]=nil;
						ui.g:Destroy();
					end;
					gi:Destroy();
				end;
				local function gi(ui)
					local si=ti[ui];
					return si and si.pos or ui.Position;
				end;
				local function ui(si,Ci)
					local zi=ti[si];
					if zi then 
						zi.pos=Ci;
						zi.g.Position=Ci+zi.d;
					else 
						si.Position=Ci;
					end;
				end;
				local function si(Ci,zi)
					local qi=ti[Ci];
					if qi then 
						qi.sz=zi;
						qi.g.Size=zi+l(qi.m*2,qi.m*2);
					else 
						Ci.Size=zi;
					end;
				end;
				R,_=setmetatable,{__mode="k"};
				local Ci=R({},_);
				local function zi(qi,ri,xi)
					if Ci[qi]==ri then 
						return;
					end;
					Ci[qi]=ri;
					fi(qi,ri,xi or 0.2,nil,true);
				end;
				local qi,ri;
				do 
				local xi={};
				xi.__index=xi;
				local function Gi(ai,mi,ci)
					local ni=kQ.mt;
					if if ni then not ni.Parent else not ni then 
						ni=QQ("TextLabel",{Size=l(0,0),TextTransparency=1,Parent=kQ.gui});
						kQ.mt=ni;
					else 
					end;
					ni.FontFace=mi or LQ.s;
					ni.TextSize=ci or 13;
					ni.Text=X(tostring(ai or""));
					return ni.TextBounds.X;
				end;
				_,R=setmetatable,{__mode="k"};
				local ai=_({},R);
				local function R(_)
					GQ(_.DescendantAdded,function(_)
						if ai[_]then 
							return;
						end;
						local mi=_:IsA("TextBox")and"PlaceholderText"or(_:IsA("TextLabel")or _:IsA("TextButton"))and"Text";
						if not mi then 
							return;
						end;
						ai[_]=true;
						local function ai()
							local ci=_[mi];
							local ni=X(ci);
							if ci~=ni then 
								_[mi]=ni;
							end;
						end;
						ai();
						GQ(_:GetPropertyChangedSignal(mi),ai);
					end);
				end;
				local function _(ai)
					local mi=setmetatable({w=ai.w or 180,aw=ai.w==nil and not ai.raw,keep=ai.keep,par=ai.par,anchor=ai.anchor,md=xQ.new(),isopen=false,px=0,py=0,an=0},xi);
					mi.box=QQ("Frame",{Size=l(mi.w,0),Visible=false,Parent=kQ.pl});
					local xQ,ci=ai.rad or 10,QQ("Frame",{Size=g(1,1),BackgroundTransparency=0,Parent=mi.box},{BackgroundColor3="pop"});
					mi.frame=ci;
					SQ(ci,xQ);
					QQ("UIGradient",{Rotation=90,Color=c(sQ,t(0.84,0.84,0.86)),Parent=ci});
					QQ("UIGradient",{Rotation=90,Transparency=O(0.1,0.75),Parent=JQ(ci,0.88)});
					hi(ci,xQ,0);
					FQ(ci);
					local t=QQ("Frame",{Size=f(1,0,0,46),BackgroundColor3=sQ,BackgroundTransparency=0,ZIndex=1,Parent=ci});
					SQ(t,xQ);
					QQ("UIGradient",{Rotation=90,Transparency=O({j(0,0.962),j(0.7,0.99),j(1,1)}),Parent=t});
					t=QQ("Frame",{Size=f(1,0,0,0),AutomaticSize=D,ZIndex=2,Parent=ci});
					mi.body=t;
					GQ(t:GetPropertyChangedSignal("AbsoluteSize"),function()
						mi:fit();
					end);
					if not(ai.raw)then 
						eQ(t,6,6,ai.title and 0 or 6,6);
						MQ(t,6);
						if ai.title then 
							mi:head(ai.title);
						end;
						mi.c=VQ(t,ai.tab,mi);
						mi.c.tmp=ai.tmp;
					end;
					return mi;
				end;
				xi.head=function(t,xQ)
					local ai=QQ("Frame",{Size=f(1,0,0,38),LayoutOrder=-1,Parent=t.body});
					t.ttl=X(tostring(xQ or""));
					QQ("TextLabel",{Position=l(12,1),Size=f(1,-48,1,0),Text=t.ttl,FontFace=LQ.h,TextSize=14,TextTruncate=UQ,Parent=ai},{TextColor3="txt"});
					xQ=QQ("Frame",{AnchorPoint=s(1,0.5),Position=f(1,-2,0.5,1),Size=l(0,24),AutomaticSize=p,Parent=ai});
					IQ(xQ,2,H.Right);
					t.hd=ai;
					t.hr=xQ;
					return ai;
				end;
				xi.fitw=function(t)
					local xQ=nQ();
					local ai,mi=if t.ttl then T(172,12+Gi(t.ttl,LQ.h,14)+16+t.hr.AbsoluteSize.X/xQ+14)else 172,t.rws;
					if mi then 
						for ci=#mi,1,-1 do 
							local ni=mi[ci];
							if ni.r.Parent then 
								ai=if ni.r.Visible then T(ai,ni.x+(ni.n and Gi(X(ni.n))+8 or 0)+ni.af.AbsoluteSize.X/xQ+26)else ai;
							else 
								y(mi,ci);
							end;
						end;
					else 
					end;
					t.w=P(Y(ai,340)+0.5);
				end;
				xi.hbtn=function(t,xQ,Gi,ai)
					local mi=QQ("ImageButton",{Size=l(24,24),BackgroundColor3=sQ,BackgroundTransparency=1,Parent=t.hr});
					SQ(mi,7);
					local ci=QQ("ImageLabel",{AnchorPoint=s(0.5,0.5),Position=g(0.5,0.5),Size=l(13,13),Image=XQ(xQ),Parent=mi},{ImageColor3="dim"});
					Ri(mi,t,function()
						w(mi,{BackgroundTransparency=ZQ.pfil},0.12,gQ);
						w(ci,{ImageColor3=tQ[Gi or"txt"]},0.12,gQ);
					end,function()
						w(mi,{BackgroundTransparency=1},0.12,gQ);
						w(ci,{ImageColor3=tQ.dim},0.12,gQ);
					end);
					GQ(mi.MouseButton1Click,ai);
					return mi,ci;
				end;
				xi.fit=function(t)
					local xQ=t.body.AbsoluteSize.Y/nQ();
					t.box.Size=l(t.w,P(xQ+0.5));
				end;
				xi.clampit=function(t)
					local xQ=t.box;
					if xQ.Parent then 
						if not(kQ.pl)then 
							return;
						end;
					else 
						return;
					end;
					local Gi,ai,mi,ci,ni=nQ(),kQ.pl.AbsolutePosition,kQ.probe.AbsolutePosition,kQ.gui.AbsoluteSize,t.frame.AbsoluteSize;
					local Oi,ji=E(ai.X+t.px*Gi,mi.X+6,T(mi.X+6,mi.X+ci.X-ni.X-6)),E(ai.Y+t.py*Gi,mi.Y+6,T(mi.Y+6,mi.Y+ci.Y-ni.Y-6));
					xQ.Position=l(P((Oi-ai.X)/Gi+0.5),P((ji-ai.Y)/Gi+0.5));
				end;
				xi.place=function(t,xQ,Gi)
					local ai,mi=nQ(),kQ.pl.AbsolutePosition;
					t.px,t.py=(xQ-mi.X)/ai,(Gi-mi.Y)/ai;
					t.box.Position=l(t.px,t.py);
					t:clampit();
					xQ,ai,mi=t.md,t.frame,function()
						t:clampit();
					end;
					xQ:add(ai:GetPropertyChangedSignal("AbsoluteSize"):Connect(mi));
				end;
				local function t(xQ)
					local Gi=xQ.cg;
					if Gi then 
						xQ.cg=nil;
						if xQ.frame.Parent==Gi then 
							xQ.frame.Parent=xQ.box;
						end;
						Gi:Destroy();
					end;
				end;
				xi.settle=function(xQ)
					xQ.an=xQ.an+1;
					t(xQ);
				end;
				xi.anim=function(xQ,Gi,ai)
					xQ.an=xQ.an+1;
					local mi=xQ.an;
					local ci=xQ.cg;
					if ci then 
					else 
						ci=QQ("CanvasGroup",{Position=l(-24,-24),Size=f(1,48,1,48),GroupTransparency=Gi and 1 or 0,Parent=xQ.box});
						eQ(ci,24,24,24,24);
						xQ.cg=ci;
						xQ.frame.Parent=ci;
					end;
					ci.Interactable=Gi;
					local ni,Oi,ji={GroupTransparency=Gi and 0 or 1},Gi and 0.2 or 0.18,Gi and gQ;
					local Gi,Ei=w(ci,ni,Oi,ji or uQ),function(uQ)
						if uQ~=fQ then 
							return;
						elseif xQ.an~=mi then 
							return;
						end;
						t(xQ);
						if ai then 
							ai();
						end;
					end;
					Gi.Completed:Once(Ei);
				end;
				xi.hide=function(t,uQ)
					if not(t.isopen)then 
						return;
					end;
					t.isopen=false;
					t.md:clean();
					if kQ.drag.own==t then 
						wQ();
					end;
					local xQ=kQ.listen;
					if xQ then 
						if xQ.c then 
							if xQ.c.pop==t then 
								kQ.listen=nil;
								xQ.lst=false;
								xQ:draw();
							end;
						end;
					end;
					xQ=t.onclose;
					if xQ then 
						t.onclose=nil;
						xQ();
					end;
					local xQ,xi=t.box;
					if t.keep then 
						xi=function()
							xQ.Visible=false;
						end;
					else 
						t.dead=true;
						xi=function()
							xQ:Destroy();
						end;
					end;
					if uQ or not Fi()then 
						t:settle();
						xi();
					else 
						t:anim(false,xi);
					end;
				end;
				qi,ri=R,_;end;
			local function R(_,t)
					local uQ=kQ.pops;
					local xQ=#uQ;
					for xi=xQ,T(_,1),-1 do 
						local Gi=uQ[xi];
						uQ[xi]=nil;
						Gi:hide(t);
					end;
					if xQ>=T(_,1)then 
						Ki();
					end;
				end;
				local function _(t)
					R(1,t);
				end;
				local function t(uQ)
					local xQ=J(kQ.pops,uQ);
					if xQ then 
						R(xQ);
					end;
				end;
				local function uQ(xQ,xi,Gi)
					local ai=kQ.pops;
					R((xQ.par and J(ai,xQ.par)or 0)+1);
					ai[#ai+1]=xQ;
					xQ.isopen=true;
					xQ.box.ZIndex=10+#ai;
					xQ.box.Visible=true;
					if xQ.aw then 
						xQ:fitw();
					end;
					xQ:fit();
					xQ:place(xi,Gi);
					if Fi()then 
						xQ:anim(true);
					else 
						xQ:settle();
					end;
					Ki();
				end;
				local function xQ(Fi)
					local xi=kQ.pops;
					for Gi=#xi,1,-1 do 
						local ai=xi[Gi];
						if lQ(ai.frame,Fi)then 
							R(Gi+1);
							return;
						elseif ai.anchor then 
							if ai.anchor.Parent then 
								if lQ(ai.anchor,Fi)then 
									R(Gi+1);
									return;
								end;
							end;
						end;
					end;
					_();
				end;
				local function Fi(xi,Gi)
					local ai=kQ.bmap[Gi];
					if ai then 
					else 
						ai={};
						kQ.bmap[Gi]=ai;
					end;
					if not(J(ai,xi))then 
						ai[#ai+1]=xi;
					end;
				end;
				local function xi(Gi,ai)
					local mi=kQ.bmap[ai];
					if not(mi)then 
						return;
					end;
					local ci=J(mi,Gi);
					if ci then 
						y(mi,ci);
					end;
					if#mi==0 then 
						kQ.bmap[ai]=nil;
					end;
				end;
				local Gi={MouseButton1=true,MouseButton2=true,MouseButton3=true};
				local function ai(mi)
					if mi then 
						if kQ.open then 
							if not(kQ.root)then 
								return false;
							end;
						else 
							return false;
						end;
					else 
						return false;
					end;
					if lQ(kQ.root,mi)then 
						return true;
					end;
					local ci=kQ.pops;
					for ni=1,#ci,1 do 
						if lQ(ci[ni].frame,mi)then 
							return true;
						end;
					end;
					return false;
				end;
				local function lQ(mi)
					if kQ.dead then 
						return;
					end;
					local ci,ni=mi.UserInputType;
					if ci==hQ then 
						ni=dQ(mi);
						kQ.tp=ni;
					else 
						if ci==KQ or ci==RQ or ci==_Q then 
							kQ.tp=nil;
							ni=(BQ());
						else 
						end;
					end;
					local RQ=kQ.listen;
					if RQ then 
						local Oi=o(mi);
						if Oi then 
							kQ.listen=nil;
							RQ.lst=false;
							if Oi=="Escape"then 
								RQ:setkey(nil);
							elseif Oi=="Backspace"then 
								RQ:setkey(nil);
							elseif Gi[Oi]and RQ.o.nomouse or Oi=="MouseButton1"and ai(ni)then 
								RQ:draw();
							else 
								if Gi[Oi]then 
									kQ.eat=RQ;
									B(0.35,function()
										if kQ.eat==RQ then 
											kQ.eat=nil;
										end;
									end);
								end;
								RQ:setkey(Oi);
							end;
							return;
						end;
					end;
					if ni then 
						if ci~=_Q then 
							if#kQ.pops>0 then 
								xQ(ni);
							end;
						end;
					end;
					if ci==hQ then 
						return;
					end;
					ci=o(mi);
					if ci then 
						if z:GetFocusedTextBox()then 
							return;
						elseif ai(ni)then 
							return;
						end;
					else 
						return;
					end;
					if ci=="Escape"then 
						if kQ.open then 
							if#kQ.pops>0 then 
								t(kQ.pops[#kQ.pops]);
								return;
							end;
						end;
					end;
					mi=kQ.bmap[ci];
					if mi then 
						for RQ=#mi,1,-1 do 
							ci=mi[RQ];
							if ci then 
								ci:bdown();
							end;
						end;
					end;
				end;
				local function RQ(_Q)
					if kQ.dead then 
						return;
					end;
					local xQ,ai=_Q.UserInputType,kQ.drag;
					if xQ==hQ then 
						local mi=kQ.tg;
						if mi then 
							if mi.i==_Q then 
								kQ.tg=nil;
								mi.tap(dQ(_Q));
							end;
						end;
					end;
					if ai.mv then 
						if xQ==KQ and not ai.ti then 
							wQ(true);
						elseif xQ==hQ then 
							if ai.ti==_Q then 
								wQ(true);
							end;
						end;
					end;
					ai=o(_Q);
					if not ai then 
						return;
					end;
					_Q=kQ.bmap[ai];
					if _Q then 
						for o=#_Q,1,-1 do 
							ai=_Q[o];
							if ai then 
								ai:bup();
							end;
						end;
					end;
				end;
				local function o(_Q)
					if kQ.dead then 
						return;
					end;
					local xQ,ai=_Q.UserInputType,kQ.drag;
					if xQ==NQ then 
						kQ.tp=nil;
						if ai.mv then 
							if not(ai.ti)then 
								ai.mv(BQ());
							end;
						end;
						Ki();
					elseif xQ==hQ then 
						local NQ=dQ(_Q);
						kQ.tp=NQ;
						local xQ=kQ.tg;
						if xQ then 
							if xQ.i==_Q then 
								local mi,ci=v(NQ.X-xQ.p0.X),v(NQ.Y-xQ.p0.Y);
								if mi>6 then 
									if mi>=ci then 
										kQ.tg=nil;
										xQ.drag(NQ);
									elseif ci>6 then 
										kQ.tg=nil;
									end;
								elseif ci>6 then 
									kQ.tg=nil;
								end;
							end;
						end;
						if ai.mv then 
							if ai.ti==_Q then 
								ai.mv(NQ);
							end;
						end;
					end;
				end;
				local function v()
					for _Q,NQ in next,kQ.bmap,nil do 
						for xQ=#NQ,1,-1 do 
							_Q=NQ[xQ];
							if _Q then 
								_Q:bup();
							end;
						end;
					end;
				end;
				local function _Q(NQ)
					local xQ=NQ and J(kQ.pops,NQ);
					R(xQ and xQ+1 or 1);
				end;
				do 
				local R={};
				R.__index=R;
				local NQ,xQ,ai=0,setmetatable,{__mode="k"};
				local mi=xQ({},ai);
				local function xQ(ai,ci,ni,Oi)
					NQ+=1;
					local ji,Ei=setmetatable,{id=NQ,kind=Oi,c=ci,o=ni,name=ni.name or ni.text or"",flag=ni.flag,cb=ni.cb or ni.callback,dis=false,an=0,tmp=ni.tmp or ci and ci.tmp or false};
					return ji(Ei,ai);
				end;
				local function NQ(ai)
					local ci=ai.h==true or(ai.o or 0)>0;
					if ai.l==ci then 
						return;
					end;
					ai.l=ci;
					local ni,Oi,ji=ai.hl,{},ci and(ai.b.soft and ZQ.phov or ZQ.hov);
					Oi.BackgroundTransparency=ji or 1;
					w(ni,Oi,0.12,gQ);
				end;
				local function ai(ci,ni)
					local Oi=ci and mi[ci];
					if Oi then 
						if not(Oi.hl)then 
							return;
						end;
					else 
						return;
					end;
					Oi.o=T(0,(Oi.o or 0)+(ni and 1 or-1));
					NQ(Oi);
				end;
				local ci={};
				ci.__index=ci;
				local function ni(Oi,ji,Ei,Pi)
					local Ti=QQ("Frame",{Size=f(1,0,0,0),AutomaticSize=D,BackgroundColor3=sQ,BackgroundTransparency=Ei and ZQ.card or 1,LayoutOrder=ji,Parent=Oi});
					if Ei then 
						SQ(Ti,7);
						JQ(Ti,ZQ.edge);
					end;
					MQ(Ti,0);
					return setmetatable({f=Ti,rows={},n=0,rad=Ei and 7 or 0,pop=Pi,soft=not Ei},ci);
				end;
				ci.fix=function(Oi)
					local ji,Ei,Pi=Oi.rows;
					for Ti=1,#ji,1 do 
						local Yi=ji[Ti];
						if Yi.r.Visible then 
							Ei,Pi=Ei or Yi,Yi;
						else 
						end;
					end;
					local Ti=Oi.rad;
					for Yi=1,#ji,1 do 
						local vi=ji[Yi];
						if vi.sp then 
							vi.sp.Visible=vi~=Ei;
						end;
						Yi=vi.hc and vi.hl;
						if Yi then 
							local ji,Zi=Ti>0 and vi==Ei,Ti>0 and vi==Pi;
							vi.hc.CornerRadius=u(0,(ji or Zi)and Ti or 0);
							if ji and not Zi then 
								Yi.Position,Yi.Size=l(0,0),f(1,0,1,Ti);
							elseif Zi and not ji then 
								Yi.Position,Yi.Size=l(0,-Ti),f(1,0,1,Ti);
							else 
								Yi.Position,Yi.Size=l(0,0),g(1,1);
							end;
						end;
					end;
					Oi.f.Visible=Ei~=nil;
				end;
				ci.add=function(Oi,ji,Ei)
					Oi.n=Oi.n+1;
					local Pi=QQ("Frame",{Size=f(1,0,0,ji),LayoutOrder=Oi.n,Parent=Oi.f});
					local Ti={r=Pi,b=Oi};
					if not(Oi.soft)then 
						Ti.sp=QQ("Frame",{Size=f(1,0,0,1),BackgroundColor3=sQ,BackgroundTransparency=ZQ.sep,ZIndex=3,Parent=Pi});
					end;
					if if Ei then not Ei else Oi.soft then 
						Ti.hl=QQ("Frame",{Size=g(1,1),BackgroundColor3=sQ,BackgroundTransparency=1,ZIndex=0,Parent=Pi});
						SQ(Ti.hl,7);
						Ri(Pi,Oi.pop,function()
							Ti.h=true;
							NQ(Ti);
						end,function()
							Ti.h=false;
							NQ(Ti);
						end);
					elseif Ei then 
					else 
						ji=QQ("Frame",{Size=g(1,1),ClipsDescendants=true,ZIndex=0,Parent=Pi});
						Ti.hl=QQ("Frame",{Size=g(1,1),BackgroundColor3=sQ,BackgroundTransparency=1,ZIndex=0,Parent=ji});
						Ti.hc=SQ(Ti.hl,0);
						Ri(Pi,Oi.pop,function()
							Ti.h=true;
							NQ(Ti);
						end,function()
							Ti.h=false;
							NQ(Ti);
						end);
					end;
					mi[Pi]=Ti;
					ji=Oi.rows;
					ji[#ji+1]=Ti;
					Oi:fix();
					return Pi,Ti;
				end;
				ci.del=function(NQ,Oi)
					local ji=mi[Oi];
					if not(ji)then 
						return;
					end;
					mi[Oi]=nil;
					local Ei=NQ.rows;
					local Pi=J(Ei,ji);
					if Pi then 
						y(Ei,Pi);
					end;
					Oi:Destroy();
					NQ:fix();
				end;
				ci.clear=function(NQ)
					local ci=NQ.rows;
					for Oi=#ci,1,-1 do 
						local ji=ci[Oi];
						mi[ji.r]=nil;
						ji.r:Destroy();
						ci[Oi]=nil;
					end;
					NQ.n=0;
					NQ:fix();
				end;
				R.get=function(NQ)
					return NQ.val;
				end;
				R.eff=function(NQ)
					return NQ.val;
				end;
				R.ser=function(NQ)
					return NQ.val;
				end;
				R.unser=function(NQ,NQ)
					return NQ;
				end;
				R.load=function(NQ)
				end;
				R.draw=function(NQ)
				end;
				R.rw=function(NQ)
					return NQ.row or NQ.host and NQ.host.row;
				end;
				R.nexta=function(NQ)
					NQ.an=NQ.an+1;
					return NQ.an*2;
				end;
				R.hostof=function(NQ)
					if NQ.accf then 
						return NQ;
					end;
					return NQ.host;
				end;
				local function NQ(ci,Oi)
					local ji=ci.accs;
					if ji then 
					else 
						ji={};
						ci.accs=ji;
					end;
					ji[#ji+1]=Oi;
					Oi.host=ci;
					if Oi.name==""then 
						Oi.name=ci.name;
					end;
				end;
				R.kbdraw=function(ci)
					local Oi=ci.bnd;
					if not(Oi)then 
						return;
					end;
					local ji,Ei=Oi.key,ci.kt;
					if ji then 
						if Ei then 
						else 
							local Pi=ci:hostof();
							if not(Pi)then 
								return;
							end;
							local Ti=QQ("TextButton",{Size=l(0,18),AutomaticSize=p,TextSize=11,BackgroundColor3=sQ,BackgroundTransparency=ZQ.ctl,LayoutOrder=(ci.lo or 1000000)-1,Parent=Pi.accf},{TextColor3="dim"});
							SQ(Ti,4);
							JQ(Ti,ZQ.ctle);
							eQ(Ti,6,6,0,0);
							GQ(Ti.MouseButton1Click,function()
								DQ(ci);
							end);
							ci.kt=Ti;
							Ei=Ti;
						end;
					else 
					end;
					if Ei then 
						Ei.Visible=ji~=nil;
						if ji then 
							Ei.Text=vQ(ji);
							w(Ei,{TextColor3=Oi.act and tQ.acc or tQ.dim},0.12,gQ);
						end;
					end;
				end;
				R.bdown=function(ci)
					local Oi=ci.bnd;
					if Oi then 
						if ci.dis then 
							return;
						elseif ci.dead then 
							return;
						end;
					else 
						return;
					end;
					if Oi.mode=="hold"then 
						if not(Oi.act)then 
							Oi.act=true;
							ci:draw();
							ci:fire();
						end;
					elseif ci.kind=="tgl"then 
						ci:set(not ci.val);
					else 
						Oi.act=not Oi.act;
						ci:draw();
						ci:fire();
					end;
				end;
				R.bup=function(ci)
					local Oi=ci.bnd;
					if Oi then 
						if Oi.mode=="hold"then 
							if Oi.act then 
								Oi.act=false;
								ci:draw();
								ci:fire();
							end;
						end;
					end;
				end;
				R.onchange=function(ci,Oi)
					local ji=ci.ucb;
					if ji then 
					else 
						ji={};
						ci.ucb=ji;
					end;
					ji[#ji+1]=Oi;
					return ci;
				end;
				R.fire=function(ci,Oi)
					local ji=ci:eff();
					if ci.flag then 
						if not(ci.tmp)then 
							iQ.flags[ci.flag]=ji;
							if ci.a~=nil then 
								iQ.flags[ci.flag.."_a"]=ci.a;
							end;
						end;
					end;
					local Ei=ci.prof;
					if Ei then 
						if not(Ei.ld)then 
							Ei.dirty=true;
							if tostring(Ei.cur)==Ei.g then 
								Ei:spread(ci);
							end;
						end;
					end;
					if not(Oi)then 
						if ci.cb then 
							k(ci.cb,ji,ci.a);
						end;
						Ei=ci.ucb;
						if Ei then 
							for Oi=1,#Ei,1 do 
								k(Ei[Oi],ji,ci.a);
							end;
						end;
					end;
					Ei=ci.dnt;
					if Ei then 
						for Oi=1,#Ei,1 do 
							Ei[Oi]:chkdep();
						end;
					end;
					if ci.ind then 
						if not(ci.tmp)then 
							pQ();
						end;
					end;
				end;
				R.dep=function(ci,Oi,ji)
					local Ei=ci.deps;
					if Ei then 
					else 
						Ei={};
						ci.deps=Ei;
					end;
					Ei[#Ei+1]={src=Oi,want=ji};
					ji=Oi.dnt;
					if ji then 
					else 
						ji={};
						Oi.dnt=ji;
					end;
					if not(J(ji,ci))then 
						ji[#ji+1]=ci;
					end;
					ci:chkdep();
					return ci;
				end;
				R.chkdep=function(ci)
					local Oi,ji=true,ci.deps;
					if ji then 
						for Ei=1,#ji,1 do 
							local Pi=ji[Ei];
							local ji,Ti=Pi.src,Pi.want;
							Ei=ji:eff();
							Pi=if type(Ti)=="function"then Ti(Ei)else if Ti==nil then Ei==true else if type(Ei)=="table"then J(Ei,Ti)~=nil else Ei==Ti;
							if if Pi then ji.dis else not Pi then 
								Oi=false;
								break;
							end;
						end;
					else 
					end;
					ci:setdis(not Oi);
				end;
				R.setdis=function(ci,Oi)
					Oi=Oi==true;
					if ci.dis==Oi then 
						return ci;
					end;
					ci.dis=Oi;
					ci:draw();
					if ci.ind then 
						if not(ci.tmp)then 
							pQ();
						end;
					end;
					local ji=ci.accs;
					if ji then 
						for Ei=1,#ji,1 do 
							ji[Ei]:setdis(Oi);
						end;
					end;
					ji=ci.dnt;
					if ji then 
						for Oi=1,#ji,1 do 
							ji[Oi]:chkdep();
						end;
					end;
					return ci;
				end;
				R.vis=function(ci,Oi)
					local ji=ci.row;
					if ji then 
						ji.Visible=Oi~=false;
						local Oi=mi[ji];
						if Oi then 
							Oi.b:fix();
						end;
					end;
					return ci;
				end;
				R.setbind=function(ci,Oi,ji)
					local Ei=ci.bnd;
					if not(Ei)then 
						return ci;
					end;
					if Ei.key then 
						xi(ci,Ei.key);
					end;
					Ei.act=false;
					Ei.key=Oi;
					if ji then 
						Ei.mode=ji;
					end;
					if Oi then 
						Fi(ci,Oi);
					end;
					ci:kbdraw();
					ci:draw();
					ci:fire();
					return ci;
				end;
				local function ci(Oi)
					if Oi then 
						t(Oi);
						Oi.md:clean();
						Oi.box:Destroy();
					end;
				end;
				R.destroy=function(Oi)
					if Oi.dead then 
						return;
					end;
					Oi.dead=true;
					local ji=Oi.bnd;
					if ji then 
						if ji.key then 
							xi(Oi,ji.key);
						end;
					end;
					if Oi.kind=="kbd"then 
						if Oi.val then 
							xi(Oi,Oi.val);
						end;
					end;
					if kQ.listen==Oi then 
						kQ.listen=nil;
					end;
					ji=J(iQ.els,Oi);
					if ji then 
						y(iQ.els,ji);
					end;
					ji=Oi.prof;
					if ji then 
						local Ei=J(ji.els,Oi);
						if Ei then 
							y(ji.els,Ei);
						end;
					end;
					if Oi.flag then 
						if iQ.fl[Oi.flag]==Oi then 
							iQ.fl[Oi.flag]=nil;
							iQ.flags[Oi.flag]=nil;
						end;
					end;
					ji=Oi.accs;
					if ji then 
						for Ei=#ji,1,-1 do 
							ji[Ei]:destroy();
						end;
					end;
					ji=Oi.host;
					if ji then 
						if ji.accs then 
							local Ei=J(ji.accs,Oi);
							if Ei then 
								y(ji.accs,Ei);
							end;
						end;
					end;
					ci(Oi.lp);
					ci(Oi.pp);
					ci(Oi.sp);
					ji=Oi.row;
					if ji then 
						local ci=mi[ji];
						if ci then 
							ci.b:del(ji);
						elseif ji.Parent then 
							ji:Destroy();
						end;
					elseif Oi.ctl then 
						Oi.ctl:Destroy();
					end;
					if Oi.kt then 
						Oi.kt:Destroy();
					end;
					pQ();
				end;
				local function mi(ci)
					if ci.tmp then 
						return;
					end;
					local Oi=iQ.els;
					Oi[#Oi+1]=ci;
					Oi=ci:ser();
					ci.def=if type(Oi)=="table"then i(Oi)else Oi;
					if ci.flag then 
						iQ.fl[ci.flag]=ci;
						iQ.flags[ci.flag]=ci:eff();
						if ci.a~=nil then 
							iQ.flags[ci.flag.."_a"]=ci.a;
						end;
						Oi=ci.c and ci.c.tab;
						local ji=Oi and Oi.prof;
						if ji then 
							if not(ci.o.noprof)then 
								ci.prof=ji;
								ji.els[#ji.els+1]=ci;
							end;
						end;
					end;
					if ci.ind then 
						if ci.ind.on then 
							pQ();
						elseif ci.bnd then 
							if ci.bnd.key then 
								pQ();
							end;
						end;
					end;
				end;
				local ci={};
				ci.__index=ci;
				VQ=function(Oi,ji,Ei)
					return setmetatable({frame=Oi,tab=ji,pop=Ei,n=0},ci);
				end;
				ci.blk=function(Oi)
					local ji=Oi.cb;
					if ji then 
					else 
						Oi.n=Oi.n+1;
						ji=ni(Oi.frame,Oi.n,true,Oi.pop);
						Oi.cb=ji;
					end;
					return ji;
				end;
				ci.brk=function(ni)
					ni.cb=nil;
				end;
				ci.row=function(ni,Oi,ji)
					return ni:blk():add(Oi or 30,ji);
				end;
				ci.free=function(ni,Oi)
					ni.cb=nil;
					ni.n=ni.n+1;
					return QQ("Frame",{Size=f(1,0,0,Oi or 0),AutomaticSize=Oi and W or D,LayoutOrder=ni.n,Parent=ni.frame});
				end;
				ci.head=function(ni,Oi)
					local ji=ni:row(32,true);
					QQ("TextLabel",{Position=l(12,0),Size=f(1,-24,1,0),Text=tostring(Oi or""),FontFace=LQ.b,TextSize=13,TextTruncate=UQ,Parent=ji});
					return ji;
				end;
				ci.space=function(ni,Oi)
					return ni:free(Oi or 6);
				end;
				ci.div=function(ni)
					local Oi=ni:free(1);
					QQ("Frame",{Position=l(6,0),Size=f(1,-12,0,1),BackgroundColor3=sQ,BackgroundTransparency=0.955,Parent=Oi});
					return Oi;
				end;
				local function ni(Oi,ji)
					local Ei=ji.pop;
					local Pi=ji:row(Ei and 28 or 30);
					local Ti,Yi=QQ("TextButton",{Size=g(1,1),ZIndex=1,Parent=Pi}),QQ("Frame",{AnchorPoint=s(1,0.5),Position=f(1,-10,0.5,0),Size=l(0,22),AutomaticSize=p,ZIndex=2,Parent=Pi});
					IQ(Yi,8,H.Right);
					local vi,Zi,Li,oi=12;
					if Oi.o.icon then 
						Zi,vi=QQ("ImageLabel",{AnchorPoint=s(0,0.5),Position=f(0,12,0.5,0),Size=l(13,13),Image=XQ(Oi.o.icon),ZIndex=2,Parent=Pi},{ImageColor3="txt"}),32;
						Li,oi=vi,Zi;
					else 
						Li,oi=vi,Zi;
					end;
					local vi,Zi;
					if Oi.name~=""then 
						Zi=QQ("TextLabel",{Position=l(Li,0),Size=f(1,-(Li+12),1,0),Text=Oi.name,TextSize=13,TextTruncate=UQ,ZIndex=2,Parent=Pi},{TextColor3="txt"});
						GQ(Yi:GetPropertyChangedSignal("AbsoluteSize"),function()
							Zi.Size=f(1,-(Li+18+Yi.AbsoluteSize.X/nQ()),1,0);
						end);
						if oi then 
							GQ(Zi:GetPropertyChangedSignal("TextColor3"),function()
								oi.ImageColor3=Zi.TextColor3;
							end);
						end;
					else 
						Zi=vi;
					end;
					if Ei then 
						ji=Ei.rws;
						if ji then 
						else 
							ji={};
							Ei.rws=ji;
						end;
						local Ei,vi=#ji+1,{r=Pi};
						vi.n,vi.af,vi.x,ji[Ei]=Zi and Oi.name,Yi,Li,vi;
					end;
					Oi.row=Pi;
					Oi.hit=Ti;
					Oi.accf=Yi;
					Oi.lbl=Zi;
					return Pi,Ti,Yi;
				end;
				local Oi=setmetatable({},R);
				Oi.__index=Oi;
				ci.toggle=function(ji,Ei)
					Ei=Ei or{};
					local Pi=xQ(Oi,ji,Ei,"tgl");
					Pi.val=Ei.default==true;
					Pi.lo=1000000;
					local Ti,Ti,Yi=ni(Pi,ji);
					ji=QQ("Frame",{Size=l(26,14),BackgroundColor3=sQ,BackgroundTransparency=ZQ.trk,LayoutOrder=Pi.lo,Parent=Yi});
					AQ(ji);
					Yi=QQ("Frame",{AnchorPoint=s(0,0.5),Position=f(0,2,0.5,0),Size=l(10,10),BackgroundTransparency=0,Parent=ji},{BackgroundColor3="knob"});
					AQ(Yi);
					Pi.trk=ji;
					Pi.kn=Yi;
					Pi.bnd={key=nil,mode=Ei.mode or"toggle",act=false};
					Pi.ind={on=Ei.ind~=nil and Ei.ind~=false,name=type(Ei.ind)=="string"and Ei.ind or""};
					GQ(Ti.MouseButton1Click,function()
						if Pi.lpd then 
							Pi.lpd=false;
							return;
						end;
						if not(Pi.dis)then 
							Pi:set(not Pi.val);
						end;
					end);
					GQ(Ti.MouseButton2Click,function()
						DQ(Pi);
					end);
					Ni(Ti,function()
						Pi.lpd=true;
						B(1,function()
							Pi.lpd=false;
						end);
						DQ(Pi);
					end);
					if Ei.bind then 
						Pi.bnd.key=Ei.bind;
						Fi(Pi,Ei.bind);
					end;
					Pi:draw(true);
					mi(Pi);
					return Pi;
				end;
				Oi.eff=function(ji)
					local Ei=ji.bnd;
					if Ei.act then 
						if Ei.mode=="hold"then 
							return not ji.val;
						end;
					end;
					return ji.val;
				end;
				Oi.set=function(ji,Ei,Pi)
					Ei=Ei==true;
					if ji.val==Ei then 
						return ji;
					end;
					ji.val=Ei;
					ji:draw();
					ji:fire(Pi);
					return ji;
				end;
				Oi.load=function(ji,Ei)
					if type(Ei)=="boolean"then 
						ji:set(Ei);
					end;
				end;
				Oi.draw=function(Oi,ji)
					local Ei,Pi=Oi:eff(),Oi.dis;
					local Ti,Yi,vi,Zi,Li,oi,Xi=Pi and tQ.faint or(Ei and Oi.o.risky and tQ.bad or tQ.txt),Ei and tQ.acc or sQ,Ei and(Pi and 0.6 or 0)or(Pi and 0.95 or ZQ.trk),Ei and sQ or tQ.knob,f(0,Ei and 14 or 2,0.5,0),Pi and 0.55 or 0,Oi.lbl;
					if ji then 
						if Xi then 
							Xi.TextColor3=Ti;
						end;
						Oi.trk.BackgroundColor3,Oi.trk.BackgroundTransparency=Yi,vi;
						Oi.kn.Position,Oi.kn.BackgroundColor3,Oi.kn.BackgroundTransparency=Li,Zi,oi;
					else 
						if Xi then 
							w(Xi,{TextColor3=Ti},0.14,gQ);
						end;
						w(Oi.trk,{BackgroundColor3=Yi,BackgroundTransparency=vi},0.16,gQ);
						w(Oi.kn,{Position=Li,BackgroundColor3=Zi,BackgroundTransparency=oi},0.2);
					end;
					Oi:kbdraw();
				end;
				R.settings=function(Oi,ji)
					ji=ji or{};
					local Ei=Oi:hostof();
					if not Ei then 
						return nil;
					end;
					local Pi,Ti=Oi.c,QQ("ImageButton",{Size=l(14,14),Image=XQ("dots"),LayoutOrder=-1,Parent=Ei.accf},{ImageColor3="dim"});
					_i(Ti,Pi.pop,"ImageColor3",tQ.dim,tQ.txt);
					local Yi=ri({w=ji.w,keep=true,anchor=Ti,par=Pi.pop,tab=Pi.tab,tmp=Oi.tmp,title=ji.title or Oi.name});
					Yi.owner=Oi;
					Yi.c.page,Yi.c.sec=Pi.page,Pi.sec;
					GQ(Ti.MouseButton1Click,function()
						if Ei.dis then 
							return;
						end;
						if Yi.isopen then 
							t(Yi);
							return;
						end;
						local ji=Ei.row;
						ai(ji,true);
						function Yi.onclose()
							ai(ji,false);
						end;
						local ji,Ei=Ti.AbsolutePosition,Ti.AbsoluteSize;
						uQ(Yi,ji.X+Ei.X+12,ji.Y-8);
					end);
					Oi.sp=Yi;
					return Yi.c;
				end;
				R.color=function(Oi,ji)
					local Ei=Oi:hostof();
					return Ei and Oi.c:colorpicker(ji or{},Ei);
				end;
				R.colorpicker=R.color;
				R.dropdown=function(Oi,ji)
					local Ei=Oi:hostof();
					return Ei and Oi.c:dropdown(ji or{},Ei);
				end;
				R.slider=function(Oi,ji)
					local Ei=Oi:hostof();
					return Ei and Oi.c:slider(ji or{},Ei);
				end;
				local Oi=setmetatable({},R);
				Oi.__index=Oi;
				local function ji(Ei,Pi,Ti)
					local Yi=QQ("Frame",{Size=l(0,22),AutomaticSize=p,LayoutOrder=Ei.lo,Parent=Pi});
					IQ(Yi,8);
					local vi=QQ("TextBox",{Size=l(0,18),AutomaticSize=p,BackgroundColor3=sQ,BackgroundTransparency=ZQ.ctl,TextSize=11,TextXAlignment=b.Center,LayoutOrder=1,Parent=Yi});
					SQ(vi,4);
					JQ(vi,ZQ.ctle);
					eQ(vi,7,7,0,0);
					QQ("UISizeConstraint",{MinSize=s(40,18),Parent=vi});
					Pi=QQ("TextButton",{Size=l(Ei.o.sw or 72,18),LayoutOrder=2,Parent=Yi});
					local Zi=QQ("Frame",{AnchorPoint=s(0,0.5),Position=g(0,0.5),Size=f(1,0,0,4),BackgroundColor3=sQ,BackgroundTransparency=ZQ.trk,Parent=Pi});
					AQ(Zi);
					local Li=QQ("Frame",{Size=g(0,1),BackgroundTransparency=0,Parent=Zi},{BackgroundColor3="acc"});
					AQ(Li);
					local oi=QQ("Frame",{AnchorPoint=s(0.5,0.5),Position=g(0,0.5),Size=l(10,10),BackgroundColor3=sQ,BackgroundTransparency=0,ZIndex=3,Parent=Zi});
					AQ(oi);
					Ei.ctl=Yi;
					Ei.vl=vi;
					Ei.trk=Pi;
					Ei.bar=Zi;
					Ei.fil=Li;
					Ei.kn=oi;
					Ei.mv=function(Yi)
						local Li,Xi=Zi.AbsolutePosition.X,Zi.AbsoluteSize.X;
						if Xi<=0 then 
							return;
						end;
						local Zi=Ei.min+E((Yi.X-Li)/Xi,0,1)*(Ei.max-Ei.min);
						if Ei.bnd.act then 
							Ei:setbv(Zi);
						else 
							Ei:set(Zi);
						end;
					end;
					Ei.mu=function()
						Ei.drg=false;
						local Yi=Ei.hov and 12 or 10;
						w(oi,{Size=l(Yi,Yi)},0.14);
						if Ei.pend then 
							Ei.pend=false;
							Ei:fire();
						end;
					end;
					local function Yi(Zi)
						Ei.drg=true;
						w(oi,{Size=l(12,12)},0.14);
						HQ(Ei.mv,Ei.mu,Ti,Zi);
					end;
					GQ(Pi.InputBegan,function(Zi)
						if Ei.dis then 
							return;
						end;
						local Li=Zi.UserInputType;
						if Li==KQ then 
							Ei.mv(BQ());
							Yi(Zi);
						elseif Li==hQ then 
							local KQ={i=Zi};
							KQ.p0=dQ(Zi);
							KQ.drag=function(Li)
								Ei.mv(Li);
								Yi(Zi);
							end;
							KQ.tap=function(Yi)
								Ei.mv(Yi);
								Ei.mu();
							end;
							kQ.tg=KQ;
							B(0.5,function()
								if kQ.tg==KQ then 
									kQ.tg=nil;
									DQ(Ei);
								end;
							end);
						end;
					end);
					GQ(Pi.MouseButton2Click,function()
						DQ(Ei);
					end);
					Ri(Pi,Ti,function()
						Ei.hov=true;
						if not(Ei.drg)then 
							w(oi,{Size=l(12,12)},0.14);
						end;
					end,function()
						Ei.hov=false;
						if not(Ei.drg)then 
							w(oi,{Size=l(10,10)},0.14);
						end;
					end);
					GQ(vi.Focused,function()
						if Ei.dis then 
							vi:ReleaseFocus();
							return;
						end;
						Ei.foc=true;
						vi.Text=tostring(Ei:eff());
						vi.TextColor3=tQ.acc;
						ai(Ei:rw(),true);
					end);
					GQ(vi.FocusLost,function()
						if Ei.foc then 
							Ei.foc=false;
							ai(Ei:rw(),false);
						end;
						local KQ=tonumber((Q(vi.Text,"[^%d%.%-]","")));
						if KQ then 
							if Ei.bnd.act then 
								Ei:setbv(KQ);
							else 
								Ei:set(KQ);
							end;
						end;
						Ei:draw();
					end);
				end;
				ci.slider=function(KQ,Ei,Pi)
					Ei=Ei or{};
					local Ti=xQ(Oi,KQ,Ei,"sld");
					Ti.min,Ti.max=Ei.min or 0,Ei.max or 100;
					Ti.dec=Ei.dec or Ei.decimals or 0;
					Ti.step=Ei.step or 10^(-Ti.dec);
					Ti.pat="%."..Ti.dec.."f";
					Ti.suf=Ei.suffix or"";
					Ti.zero=Ei.zero;
					Ti.val=Ti:rnd(Ei.default or Ti.min);
					Ti.bnd={key=nil,mode=Ei.mode or"hold",act=false,v=Ti.val};
					Ti.ind={on=Ei.ind~=nil and Ei.ind~=false,name=type(Ei.ind)=="string"and Ei.ind or""};
					if Ei.bindvalue~=nil then 
						Ti.bnd.v=Ti:rnd(Ei.bindvalue);
					end;
					if Pi then 
						NQ(Pi,Ti);
						Ti.lo=Pi:nexta();
						ji(Ti,Pi.accf,KQ.pop);
					else 
						Ti.lo=1000000;
						local Pi,Pi=ni(Ti,KQ);
						ji(Ti,Ti.accf,KQ.pop);
						GQ(Pi.MouseButton2Click,function()
							DQ(Ti);
						end);
						Ni(Pi,function()
							DQ(Ti);
						end);
					end;
					if Ei.bind then 
						Ti.bnd.key=Ei.bind;
						Fi(Ti,Ei.bind);
					end;
					Ti:draw();
					mi(Ti);
					return Ti;
				end;
				Oi.rnd=function(KQ,Ni)
					local ji,Ei=KQ.min,KQ.max;
					Ni=E(tonumber(Ni)or ji,ji,Ei);
					local Pi=KQ.step;
					Ni=if Pi>0 then ji+P((Ni-ji)/Pi+0.5)*Pi else Ni;
					return tonumber(Z(KQ.pat,E(Ni,ji,Ei)));
				end;
				Oi.eff=function(KQ)
					local Ni=KQ.bnd;
					if Ni then 
						if Ni.act then 
							return Ni.v;
						end;
					end;
					return KQ.val;
				end;
				Oi.set=function(KQ,Ni,ji)
					Ni=KQ:rnd(Ni);
					if Ni==KQ.val then 
						return KQ;
					end;
					KQ.val=Ni;
					KQ:draw();
					if KQ.bnd.act then 
						return KQ;
					end;
					if KQ.drg then 
						if KQ.o.release then 
							KQ.pend=true;
							return KQ;
						end;
					end;
					KQ:fire(ji);
					return KQ;
				end;
				Oi.setbv=function(KQ,Ni)
					Ni=KQ:rnd(Ni);
					local ji=KQ.bnd;
					if ji.v==Ni then 
						return KQ;
					end;
					ji.v=Ni;
					if ji.act then 
						KQ:draw();
						KQ:fire();
					end;
					return KQ;
				end;
				Oi.load=function(KQ,Ni)
					if type(Ni)=="number"then 
						KQ:set(Ni);
					end;
				end;
				Oi.fmtv=function(KQ,Ni)
					local ji=KQ.o.fmt;
					if ji then 
						return ji(Ni);
					end;
					if KQ.zero then 
						if Ni<=KQ.min then 
							return KQ.zero;
						end;
					end;
					return Z(KQ.pat,Ni)..KQ.suf;
				end;
				Oi.draw=function(Z)
					local KQ,Ni,Oi,ji=Z:eff(),Z.dis,Z.bnd,Z.max-Z.min;
					local Ei=ji>0 and(KQ-Z.min)/ji or 0;
					if Z.drawn then 
						w(Z.fil,{Size=g(Ei,1)},0.12);
						w(Z.kn,{Position=g(Ei,0.5)},0.12);
					else 
						Z.drawn=true;
						Z.fil.Size=g(Ei,1);
						Z.kn.Position=g(Ei,0.5);
					end;
					Z.fil.BackgroundTransparency=Ni and 0.6 or 0;
					Z.kn.BackgroundTransparency=Ni and 0.6 or 0;
					if Z.lbl then 
						Z.lbl.TextColor3=Ni and tQ.faint or tQ.txt;
					end;
					if not(Z.vl:IsFocused())then 
						Z.vl.Text=Z:fmtv(KQ);
						Ei,ji=Z.vl,Ni and tQ.faint or(Oi.act and tQ.acc or tQ.txt);
						Ei.TextColor3=ji;
					end;
					Z.vl.TextEditable=not Ni;
					Z:kbdraw();
				end;
				local Z=setmetatable({},R);
				Z.__index=Z;
				local function KQ(Ni,Oi,ji,Ei)
					if ji then 
						for ji,Pi in next,Oi,nil do 
							Ni[ji]=Pi;
						end;
					else 
						w(Ni,Oi,Ei or 0.12,gQ);
					end;
				end;
				local function Ni(Oi)
					local ji=QQ("UIGradient",{Enabled=false,Parent=Oi});
					local function Ei()
						local Pi=Oi.AbsoluteSize.X;
						local Ti=Pi>1 and Oi.TextBounds.X>Pi+1.5;
						ji.Enabled=Ti;
						if Ti then 
							local Ti=E(1-18*nQ()/Pi,0.05,0.95);
							ji.Transparency=O({j(0,0),j(Ti,0),j(1,1)});
						end;
					end;
					GQ(Oi:GetPropertyChangedSignal("TextBounds"),Ei);
					GQ(Oi:GetPropertyChangedSignal("AbsoluteSize"),Ei);
					Ei();
				end;
				local function j(Oi,ji,Ei,Pi,Ti)
					Ti=Ti or 22;
					local Yi=QQ("TextButton",{Size=l(Pi and 0 or ji,Ti),AutomaticSize=Pi and p or W,BackgroundColor3=sQ,BackgroundTransparency=ZQ.ctl,LayoutOrder=Ei or 0,Parent=Oi});
					SQ(Yi,6);
					Oi=JQ(Yi,ZQ.ctle);
					eQ(Yi,9,8,0,0);
					IQ(Yi,Pi and 2 or 6);
					ji=QQ("TextLabel",{Size=Pi and l(0,Ti)or f(1,-16,1,0),AutomaticSize=Pi and p or W,TextSize=12,ClipsDescendants=true,LayoutOrder=1,Parent=Yi},{TextColor3="sub"});
					if Pi then 
						eQ(ji,0,4,0,0);
						QQ("UISizeConstraint",{MaxSize=s(154,Ti),Parent=ji});
					end;
					Ni(ji);
					return Yi,ji,QQ("ImageLabel",{Size=l(10,10),Image=XQ("chevron"),LayoutOrder=2,Parent=Yi},{ImageColor3="dim"}),Oi;
				end;
				local function Oi(ji,Ei)
					local Pi=QQ("TextButton",{Size=l(0,22),AutomaticSize=p,LayoutOrder=Ei or 0,Parent=ji});
					IQ(Pi,1);
					ji=QQ("TextLabel",{Size=l(0,22),AutomaticSize=p,TextSize=13,ClipsDescendants=true,LayoutOrder=1,Parent=Pi},{TextColor3="sub"});
					eQ(ji,0,4,0,0);
					QQ("UISizeConstraint",{MaxSize=s(122,22),Parent=ji});
					Ni(ji);
					return Pi,ji,(QQ("ImageLabel",{Size=l(12,12),Image=XQ("right"),LayoutOrder=2,Parent=Pi},{ImageColor3="dim"}));
				end;
				ci.dropdown=function(Ni,ji,Ei)
					ji=ji or{};
					local Pi=xQ(Z,Ni,ji,"drp");
					Pi.multi=ji.multi==true;
					Pi.values=ji.values or ji.options or{};
					if Pi.multi then 
						Pi.val={};
						local Ti=ji.default;
						if type(Ti)=="table"then 
							for Yi=1,#Ti,1 do 
								Pi.val[Yi]=Ti[Yi];
							end;
						elseif Ti~=nil then 
							Pi.val[1]=Ti;
						end;
					else 
						Pi.val=ji.default;
						if Pi.val==nil then 
							if not(ji.none)then 
								Pi.val=Pi.values[1];
							end;
						end;
					end;
					Pi.srt=function(Ti,Yi)
						return(J(Pi.values,Ti)or 0)<(J(Pi.values,Yi)or 0);
					end;
					Pi.ind={on=ji.ind~=nil and ji.ind~=false,name=type(ji.ind)=="string"and ji.ind or""};
					local Ti=Ni.pop;
					Pi.fly=Ti~=nil and ji.par==nil and ji.box~=true;
					local Yi,vi,Zi=ji.par,ji.w or 112,ji.lo;
					if Ei then 
						NQ(Ei,Pi);
						Pi.lo=Ei:nexta();
						Yi,vi,Zi=Ei.accf,ji.w or 96,Pi.lo;
					else 
						if Yi then 
						else 
							Pi.lo=1000000;
							local Ei,Li=ni(Pi,Ni);
							Yi,Zi=Pi.accf,Pi.lo;
							GQ(Li.MouseButton1Click,function()
								Pi:flip();
							end);
							GQ(Li.MouseButton2Click,function()
								DQ(Pi);
							end);
							if Pi.fly then 
								Ri(Ei,Ti,function()
									Pi.rh=true;
									Pi:draw();
								end,function()
									Pi.rh=false;
									Pi:draw();
								end);
							end;
						end;
					end;
					if Pi.fly then 
						Pi.btn,Pi.t,Pi.ch=Oi(Yi,Zi);
					else 
						Pi.btn,Pi.t,Pi.ch,Pi.sk=j(Yi,vi,Zi,ji.auto,ji.h);
					end;
					Pi.ctl=Pi.btn;
					Ri(Pi.btn,Ti,function()
						Pi.bh=true;
						Pi:draw();
					end,function()
						Pi.bh=false;
						Pi:draw();
					end);
					GQ(Pi.btn.MouseButton1Click,function()
						Pi:flip();
					end);
					Pi:draw(true);
					mi(Pi);
					return Pi;
				end;
				Z.flip=function(j)
					if j.dis then 
						return;
					end;
					if j.lp then 
						if j.lp.isopen then 
							t(j.lp);
						else 
							j:openlist();
						end;
					else 
						j:openlist();
					end;
				end;
				Z.has=function(j,Ni)
					if j.multi then 
						return J(j.val,Ni)~=nil;
					end;
					return j.val==Ni;
				end;
				Z.none=function(j)
					if j.multi then 
						return#j.val==0;
					end;
					return j.val==nil;
				end;
				Z.text=function(j)
					if j:none()then 
						return j.o.empty or(j.multi and not j.fly and"None"or"Select");
					end;
					if j.multi then 
						local Ni=#j.val;
						local Oi=table.create(Ni);
						for ji=1,Ni,1 do 
							Oi[ji]=tostring(j.val[ji]);
						end;
						return M(Oi,", ");
					end;
					return tostring(j.val);
				end;
				Z.draw=function(j,Ni)
					local Oi=j.dis;
					if Oi then 
						if j.lp then 
							t(j.lp);
							return;
						end;
					end;
					local ji,Ei,Pi=j.lp~=nil,if Oi then not Oi else j.bh or j.rh,j:none();
					j.t.Text=j:text();
					local Ti,Yi;
					if Oi then 
						Ti,Yi=tQ.faint,tQ.faint;
					else 
						Ti,Yi=(ji or Ei)and tQ.txt or(Pi and tQ.dim or tQ.sub),ji and tQ.txt or(Ei and tQ.sub or tQ.dim);
					end;
					KQ(j.t,{TextColor3=Ti},Ni);
					Pi=j.sk;
					if Pi then 
						local Ti,vi=j.btn,{};
						vi.BackgroundTransparency=(ji or Ei)and ZQ.ctlh or ZQ.ctl;
						KQ(Ti,vi,Ni);
						KQ(Pi,{Transparency=ji and 0.88 or ZQ.ctle},Ni);
						Ti,vi=j.ch,{ImageColor3=Yi};
						vi.Rotation=ji and 180 or 0;
						KQ(Ti,vi,Ni,0.16);
					else 
						KQ(j.ch,{ImageColor3=Yi},Ni);
					end;
					if j.lbl then 
						j.lbl.TextColor3=Oi and tQ.faint or tQ.txt;
					end;
					ji=j.items;
					if ji then 
						Oi,Pi,Ei=j.hv,j.multi;
						for Ti=1,#ji,1 do 
							local Yi=ji[Ti];
							local ji,vi=j:has(Yi.v),Oi==Yi;
							Ei=Ei or(ji and not Pi and Ti or nil);
							local Ti,Zi=Yi.t,{};
							Zi.TextColor3=(ji or vi)and tQ.txt or tQ.sub;
							KQ(Ti,Zi,Ni,0.1);
							if Pi then 
								KQ(Yi.m,{BackgroundColor3=ji and tQ.acc or sQ,BackgroundTransparency=ji and 0 or ZQ.trk},Ni,0.14);
								KQ(Yi.k,{Position=f(0,ji and 12 or 2,0.5,0),BackgroundColor3=ji and sQ or tQ.knob},Ni,0.18);
							end;
						end;
						if j.cap then 
							j.cap(Oi and Oi.i,Ei,Ni);
						end;
					end;
				end;
				Z.set=function(j,Ni,Oi)
					if j.multi then 
						local ji=j.val;
						Ni=if Ni==ji then(i(Ni))else Ni;
						e(ji);
						if type(Ni)=="table"then 
							for Ei=1,#Ni,1 do 
								local Pi=Ni[Ei];
								if J(j.values,Pi)then 
									if not(J(ji,Pi))then 
										ji[#ji+1]=Pi;
									end;
								end;
							end;
						elseif Ni~=nil then 
							if J(j.values,Ni)then 
								ji[1]=Ni;
							end;
						end;
						I(ji,j.srt);
					else 
						if Ni~=nil then 
							if not(J(j.values,Ni))then 
								return j;
							end;
						end;
						if j.val==Ni then 
							return j;
						end;
						j.val=Ni;
					end;
					j:draw();
					j:fire(Oi);
					return j;
				end;
				Z.pick=function(j,Ni)
					local Oi=j.val;
					local ji=J(Oi,Ni);
					if ji then 
						if j.o.min1 then 
							if#Oi==1 then 
								return;
							end;
						end;
						y(Oi,ji);
					else 
						Oi[#Oi+1]=Ni;
						I(Oi,j.srt);
					end;
					j:draw();
					j:fire();
				end;
				Z.setvalues=function(j,Ni)
					j.values=Ni or{};
					if j.multi then 
						Ni=j.val;
						for Oi=#Ni,1,-1 do 
							if not(J(j.values,Ni[Oi]))then 
								y(Ni,Oi);
							end;
						end;
					elseif j.val~=nil then 
						if not(J(j.values,j.val))then 
							j.val=j.values[1];
						end;
					end;
					if j.lp then 
						if j.lp.isopen then 
							t(j.lp);
						end;
					end;
					j:draw();
					j:fire();
					return j;
				end;
				Z.ser=function(j)
					if j.multi then 
						return i(j.val);
					end;
					return j.val;
				end;
				Z.load=function(j,i)
					if j.multi then 
						if type(i)=="table"then 
							j:set(i);
						end;
					elseif i~=nil then 
						j:set(i);
					end;
				end;
				Z.openlist=function(j)
					local Z,i,Ni,Oi=j.btn,j.fly,j.c and j.c.pop,j:rw();
					local ji,Ei=nQ(),j.values;
					local Pi,Ti,Yi,vi,Zi,Li=#Ei,j.multi,28,2,8,5;
					local oi=T(1,Y(Pi,Zi));
					local Xi,Qi=oi*Yi+(oi-1)*vi+10,ri({w=140,raw=true,rad=8,anchor=Oi or Z,par=Ni});
					local Si=T(Pi,1)*Yi+T(Pi-1,0)*vi+10;
					local Ai=QQ("ScrollingFrame",{Size=f(1,0,0,Xi),CanvasSize=f(0,0,0,Si),AutomaticCanvasSize=W,ZIndex=2,Parent=Qi.body});
					local W=QQ("Frame",{Position=l(Li,Li),Size=f(1,-10,0,Yi),BackgroundColor3=sQ,BackgroundTransparency=1,ZIndex=2,Parent=Ai});
					SQ(W,6);
					local Ji=JQ(W,1);
					Si=QQ("Frame",{Position=l(Li,Li),Size=f(1,-10,0,0),AutomaticSize=D,ZIndex=3,Parent=Ai});
					MQ(Si,vi);
					if Pi==0 then 
						QQ("TextLabel",{Size=f(1,0,0,Yi),Text="Nothing here",TextSize=13,TextXAlignment=b.Center,ZIndex=3,Parent=Si},{TextColor3="dim"});
					end;
					local yi;
					local ei=0;
					local function Mi(Ii,ii)
						local ki=Ii~=nil;
						if ki then 
							local Bi=l(Li,Li+(Ii-1)*(Yi+vi));
							if ii then 
								W.Position=Bi;
							elseif yi==nil then 
								W.Position=Bi;
							elseif yi~=Ii then 
								w(W,{Position=Bi},0.22);
							end;
						end;
						yi=Ii;
						KQ(W,{BackgroundTransparency=ki and 0.955 or 1},ii,0.14);
						KQ(Ji,{Transparency=ki and 0.93 or 1},ii,0.14);
					end;
					local function W(KQ,vi,Li)
						ei+=1;
						if KQ then 
							Mi(KQ or vi,Li);
							return;
						elseif Li then 
							Mi(KQ or vi,Li);
							return;
						end;
						local KQ=ei;
						B(0.08,function()
							if ei==KQ then 
								if j.cap==W then 
									Mi(vi);
								end;
							end;
						end);
					end;
					j.cap=W;
					local KQ,vi,Li=table.create(Pi),Ti and 40 or 10;
					local Ji=0;
					for yi=1,Pi,1 do 
						local ei=Ei[yi];
						local Mi=j:has(ei);
						Li=Li or(Mi and yi or nil);
						local Ii=QQ("TextButton",{Size=f(1,0,0,Yi),LayoutOrder=yi,ZIndex=3,Parent=Si});
						local Yi=QQ("TextLabel",{Position=l(10,0),Size=f(1,-(10+vi),1,0),Text=tostring(ei),TextSize=13,TextColor3=Mi and tQ.txt or tQ.sub,TextTruncate=UQ,ZIndex=3,Parent=Ii});
						local ii,ki;
						if Ti then 
							ii=QQ("Frame",{AnchorPoint=s(1,0.5),Position=f(1,-9,0.5,0),Size=l(22,12),BackgroundColor3=Mi and tQ.acc or sQ,BackgroundTransparency=Mi and 0 or ZQ.trk,ZIndex=3,Parent=Ii});
							AQ(ii);
							ki=QQ("Frame",{AnchorPoint=s(0,0.5),Position=f(0,Mi and 12 or 2,0.5,0),Size=l(8,8),BackgroundColor3=Mi and sQ or tQ.knob,BackgroundTransparency=0,ZIndex=3,Parent=ii});
							AQ(ki);
						else 
						end;
						Ji=T(Ji,Yi.TextBounds.X);
						local Mi={b=Ii,t=Yi,m=ii,k=ki,v=ei,i=yi};
						Ri(Ii,Qi,function()
							j.hv=Mi;
							j:draw();
						end,function()
							if j.hv==Mi then 
								j.hv=nil;
								j:draw();
							end;
						end);
						GQ(Ii.MouseButton1Click,function()
							if j.multi then 
								j:pick(ei);
							else 
								t(Qi);
								j:set(ei);
							end;
						end);
						KQ[yi]=Mi;
					end;
					Si=i and 0 or Z.AbsoluteSize.X/ji;
					Qi.w=P(E(T(Ji+10+vi+10+4,j.o.lw or 0,132),Si,T(Si,280))+0.5);
					j.items=KQ;
					j.lp=Qi;
					ai(Oi,true);
					Qi.onclose=function()
						j.items=nil;
						j.hv=nil;
						j.lp=nil;
						j.cap=nil;
						ai(Oi,false);
						j:draw();
					end;
					if Li then 
						if Pi>Zi then 
							Ai.CanvasPosition=s(0,T(0,(Li-1)*30-P((oi-1)/2)*30));
						end;
					end;
					Si,Zi,Ei,Pi,KQ,Ai=kQ.probe.AbsolutePosition,kQ.gui.AbsoluteSize,Qi.w*ji,Xi*ji;
					if i and Ni then 
						Xi,vi,oi=Ni.frame.AbsolutePosition,Ni.frame.AbsoluteSize,Oi or Z;
						KQ=Xi.X+vi.X+6*ji;
						KQ,Ai=if KQ+Ei>Si.X+Zi.X-6 then Xi.X-6*ji-Ei else KQ,oi.AbsolutePosition.Y+(oi.AbsoluteSize.Y-Pi)/2;
					else 
						local i,Ni=Z.AbsolutePosition,Z.AbsoluteSize;
						KQ,Ai=j.o.par and i.X or i.X+Ni.X-Ei,i.Y+Ni.Y+4*ji;
						Ai=if Ai+Pi>Si.Y+Zi.Y-6 then if i.Y-4*ji-Pi>=Si.Y+6 then i.Y-4*ji-Pi else Ai else Ai;
					end;
					W(nil,(if Ti then not Ti else Li)or nil,true);
					uQ(Qi,KQ,Ai);
					j:draw();
				end;
				local j=setmetatable({},R);
				j.__index=j;
				local function Z(i,W,KQ)
					if not(jQ.checker)then 
						return nil;
					end;
					local Ni=QQ("ImageLabel",{Size=g(1,1),Image=jQ.checker,ScaleType=Enum.ScaleType.Tile,TileSize=l(W or 8,W or 8),ResampleMode=Enum.ResamplerMode.Pixelated,Parent=i});
					if KQ==true then 
						AQ(Ni);
					elseif KQ then 
						SQ(Ni,KQ);
					end;
					return Ni;
				end;
				local function i(W,KQ,Ni,Oi)
					local ji=QQ("Frame",{AnchorPoint=s(0.5,0.5),Position=g(0,0.5),Size=l(KQ,Ni),BackgroundTransparency=0,ZIndex=5,Parent=W});
					SQ(ji,Oi);
					QQ("UIStroke",{Color=sQ,Thickness=2,Parent=ji});
					W=QQ("Frame",{AnchorPoint=s(0.5,0.5),Position=g(0.5,0.5),Size=l(KQ+5,Ni+5),ZIndex=4,Parent=ji});
					SQ(W,Oi+2);
					QQ("UIStroke",{Color=CQ,Transparency=0.72,Thickness=1,Parent=W});
					return ji;
				end;
				local W={"RGB","HEX","HSV"};
				ci.colorpicker=function(KQ,Ni,Oi)
					Ni=Ni or{};
					local ji=xQ(j,KQ,Ni,"cpk");
					local Ei=Ni.default or Ni.color or sQ;
					ji.val=Ei;
					ji.a=Ni.alpha or 1;
					ji.h,ji.s,ji.v=Ei:ToHSV();
					Ei=nil;
					if Oi then 
						NQ(Oi,ji);
						ji.lo=Oi:nexta();
						Ei=Oi.accf;
					else 
						ji.lo=1000000;
						local NQ,NQ=ni(ji,KQ);
						Ei=ji.accf;
						GQ(NQ.MouseButton1Click,function()
							ji:flip();
						end);
					end;
					Oi=QQ("TextButton",{Size=l(16,16),LayoutOrder=ji.lo,Parent=Ei});
					SQ(Oi,5);
					Z(Oi,4,5);
					ji.swc=QQ("Frame",{Size=g(1,1),BackgroundTransparency=0,ZIndex=2,Parent=Oi});
					SQ(ji.swc,5);
					JQ(Oi,0.86);
					ji.sw=Oi;
					ji.ctl=Oi;
					GQ(Oi.MouseButton1Click,function()
						ji:flip();
					end);
					ji:draw();
					mi(ji);
					return ji;
				end;
				j.flip=function(KQ)
					if KQ.dis then 
						return;
					end;
					if KQ.pp then 
						if KQ.pp.isopen then 
							t(KQ.pp);
						else 
							KQ:openpick();
						end;
					else 
						KQ:openpick();
					end;
				end;
				j.ser=function(KQ)
					return PQ(KQ.val,KQ.a);
				end;
				j.unser=function(KQ,KQ)
					return TQ(KQ)or KQ;
				end;
				j.load=function(KQ,NQ)
					local Ni,Oi=TQ(NQ);
					if Ni then 
						KQ:set(Ni,Oi);
					end;
				end;
				j.set=function(KQ,NQ,Ni,Oi)
					if typeof(NQ)~="Color3"then 
						return KQ;
					end;
					Ni=Ni or KQ.a;
					if NQ==KQ.val then 
						if Ni==KQ.a then 
							return KQ;
						end;
					end;
					KQ.val=NQ;
					KQ.a=Ni;
					local Ni,ji,Ei=NQ:ToHSV();
					if ji>0 then 
						if Ei>0 then 
							KQ.h=Ni;
						end;
					end;
					KQ.s=ji;
					KQ.v=Ei;
					KQ:draw();
					KQ:fire(Oi);
					return KQ;
				end;
				j.sethsv=function(KQ,NQ,Ni,Oi,ji)
					KQ.h=NQ;
					KQ.s=Ni;
					KQ.v=Oi;
					if ji then 
						KQ.a=ji;
					end;
					KQ.val=F(NQ,Ni,Oi);
					KQ:draw();
					KQ:fire();
				end;
				j.draw=function(KQ)
					KQ.swc.BackgroundColor3=KQ.val;
					KQ.swc.BackgroundTransparency=KQ.dis and Y(1,1.55-KQ.a)or 1-KQ.a;
					if KQ.lbl then 
						KQ.lbl.TextColor3=KQ.dis and tQ.faint or tQ.txt;
					end;
					local NQ=KQ.pu;
					if NQ then 
						NQ();
					end;
				end;
				j.openpick=function(j)
					local KQ,NQ,Ni,Oi=j,196,6,184;
					local ji=ri({w=NQ,raw=true,rad=8,anchor=j.row or j.sw,par=j.c and j.c.pop});
					KQ.pp=ji;
					local Ei=QQ("Frame",{Size=l(NQ,170),ZIndex=2,Parent=ji.body});
					local Pi=QQ("TextButton",{Position=l(Ni,Ni),Size=l(Oi,100),BackgroundTransparency=0,Parent=Ei});
					SQ(Pi,5);
					NQ=QQ("Frame",{Size=g(1,1),BackgroundColor3=sQ,BackgroundTransparency=0,Parent=Pi});
					SQ(NQ,5);
					QQ("UIGradient",{Transparency=O(0,1),Parent=NQ});
					NQ=QQ("Frame",{Size=g(1,1),BackgroundColor3=CQ,BackgroundTransparency=0,Parent=Pi});
					SQ(NQ,5);
					QQ("UIGradient",{Rotation=90,Transparency=O(1,0),Parent=NQ});
					NQ=QQ("Frame",{Size=g(1,1),ZIndex=3,Parent=Pi});
					SQ(NQ,5);
					JQ(NQ,0.92);
					local Ti=QQ("Frame",{AnchorPoint=s(0.5,0.5),Size=l(9,9),ZIndex=5,Parent=Pi});
					AQ(Ti);
					QQ("UIStroke",{Color=sQ,Thickness=2,Parent=Ti});
					NQ=QQ("Frame",{AnchorPoint=s(0.5,0.5),Position=g(0.5,0.5),Size=l(14,14),ZIndex=4,Parent=Ti});
					AQ(NQ);
					QQ("UIStroke",{Color=CQ,Transparency=0.72,Thickness=1,Parent=NQ});
					local function Yi(vi)
						local Zi=QQ("TextButton",{Position=l(Ni,vi-8),Size=l(Oi,16),Parent=Ei});
						vi=QQ("Frame",{AnchorPoint=s(0,0.5),Position=g(0,0.5),Size=f(1,0,0,8),BackgroundColor3=sQ,BackgroundTransparency=1,Parent=Zi});
						SQ(vi,3);
						return Zi,vi,i(vi,6,12,2);
					end;
					local i,vi,Zi=Yi(117);
					vi.BackgroundTransparency=0;
					NQ=table.create(7);
					for Li=0,6,1 do 
						NQ[Li+1]=n(Li/6,F(Li/6%1,1,1));
					end;
					QQ("UIGradient",{Color=c(NQ),Parent=vi});
					local c,n,Li=Yi(133);
					Z(n,4,3);
					local Z=QQ("Frame",{Size=g(1,1),BackgroundTransparency=0,ZIndex=2,Parent=n});
					SQ(Z,3);
					QQ("UIGradient",{Transparency=O(1,0),Parent=Z});
					local O=QQ("Frame",{Position=l(Ni,144),Size=l(Oi,20),Parent=Ei});
					IQ(O,4);
					NQ=QQ("TextButton",{Size=l(36,20),LayoutOrder=1,Parent=O});
					local Ni=QQ("ImageLabel",{AnchorPoint=s(0,0.5),Position=f(0,1,0.5,0),Size=l(9,9),Image=XQ("chevron"),Parent=NQ},{ImageColor3="dim"});
					local Oi=QQ("TextLabel",{Position=l(13,0),Size=f(1,-13,1,0),TextSize=11,Parent=NQ},{TextColor3="sub"});
					Ri(NQ,ji,function()
						w(Oi,{TextColor3=tQ.txt},0.12,gQ);
						w(Ni,{ImageColor3=tQ.sub},0.12,gQ);
					end,function()
						w(Oi,{TextColor3=tQ.sub},0.12,gQ);
						w(Ni,{ImageColor3=tQ.dim},0.12,gQ);
					end);
					local function Ni(Ei,Yi)
						local oi=QQ("TextBox",{Size=l(Yi or 27,20),BackgroundColor3=sQ,BackgroundTransparency=ZQ.ctl,TextSize=11,TextXAlignment=b.Center,ClipsDescendants=true,LayoutOrder=Ei,Parent=O});
						SQ(oi,4);
						local Ei=JQ(oi,ZQ.ctle);
						GQ(oi.Focused,function()
							w(Ei,{Color=tQ.acc,Transparency=0.5},0.14,gQ);
						end);
						GQ(oi.FocusLost,function()
							w(Ei,{Color=sQ,Transparency=ZQ.ctle},0.14,gQ);
						end);
						return oi;
					end;
					local Ei={};
					U:ds(Ei,0,Ni(2),Ni(3),(Ni(4)));
					local Yi=Ni(5,89);
					local oi=Ni(6);
					local Ni=QQ("ImageButton",{Size=l(20,20),BackgroundColor3=sQ,BackgroundTransparency=ZQ.ctl,LayoutOrder=7,Parent=O});
					SQ(Ni,4);
					JQ(Ni,ZQ.ctle);
					local O=QQ("ImageLabel",{AnchorPoint=s(0.5,0.5),Position=g(0.5,0.5),Size=l(11,11),Image=XQ("copy"),Parent=Ni},{ImageColor3="dim"});
					Ri(Ni,ji,function()
						w(Ni,{BackgroundTransparency=ZQ.ctlh},0.12,gQ);
						w(O,{ImageColor3=tQ.txt},0.12,gQ);
					end,function()
						w(Ni,{BackgroundTransparency=ZQ.ctl},0.12,gQ);
						w(O,{ImageColor3=tQ.dim},0.12,gQ);
					end);
					local function O()
						local Xi=KQ.cm or"RGB";
						Oi.Text=Xi;
						local Oi=Xi=="HEX";
						for Qi=1,3,1 do 
							Ei[Qi].Visible=not Oi;
						end;
						Yi.Visible=Oi;
						return Xi;
					end;
					KQ.pu=function()
						local Oi,Xi=F(KQ.h,1,1),KQ.val;
						Pi.BackgroundColor3=Oi;
						Ti.Position=g(KQ.s,1-KQ.v);
						Zi.Position=g(KQ.h,0.5);
						Zi.BackgroundColor3=Oi;
						Z.BackgroundColor3=Xi;
						Li.Position=g(KQ.a,0.5);
						Li.BackgroundColor3=Xi;
						Oi=if(KQ.cm or"RGB")=="HSV"then{P(KQ.h*360+0.5),P(KQ.s*100+0.5),P(KQ.v*100+0.5)}else{P(Xi.R*255+0.5),P(Xi.G*255+0.5),P(Xi.B*255+0.5)};
						for F=1,3,1 do 
							if not(Ei[F]:IsFocused())then 
								Ei[F].Text=tostring(Oi[F]);
							end;
						end;
						if not(Yi:IsFocused())then 
							Yi.Text=PQ(Xi);
						end;
						if not(oi:IsFocused())then 
							oi.Text=tostring(P(KQ.a*255+0.5));
						end;
					end;
					O();
					GQ(NQ.MouseButton1Click,function()
						KQ.cm=W[(J(W,KQ.cm or"RGB")or 0)%#W+1];
						O();
						KQ.pu();
					end);
					for F=1,3,1 do 
						local O=Ei[F];
						GQ(O.FocusLost,function()
							local Z=tonumber((Q(O.Text,"[^%d%.]","")));
							if Z then 
								if(KQ.cm or"RGB")=="HSV"then 
									local O,W,Oi=KQ.h,KQ.s,KQ.v;
									if F==1 then 
										O=E(Z,0,359.9)/360;
									else 
										if F==2 then 
											W=E(Z,0,100)/100;
										else 
											Oi=E(Z,0,100)/100;
										end;
									end;
									KQ:sethsv(O,W,Oi);
								else 
									local O=KQ.val;
									local W={O.R*255,O.G*255,O.B*255,[F]=E(Z,0,255)};
									KQ:set(h(W[1],W[2],W[3]));
								end;
							end;
							if KQ.pu then 
								KQ.pu();
							end;
						end);
					end;
					GQ(Yi.FocusLost,function()
						local F=Yi.Text;
						local O,Z=TQ(F);
						if O then 
							KQ:set(O,#Q(F,"[^%x]","")==8 and Z or KQ.a);
						end;
						if KQ.pu then 
							KQ.pu();
						end;
					end);
					GQ(oi.FocusLost,function()
						local F=tonumber((Q(oi.Text,"[^%d%.]","")));
						if F then 
							KQ:sethsv(KQ.h,KQ.s,KQ.v,E(F,0,255)/255);
						end;
						if KQ.pu then 
							KQ.pu();
						end;
					end);
					GQ(Ni.MouseButton1Click,function()
						local F=PQ(KQ.val,KQ.a);
						if pcall(setclipboard,F)then 
							iQ:notify("Copied {"..F.."}");
						end;
					end);
					local function F(O,Z)
						GQ(O.InputBegan,function(O)
							local W=O.UserInputType;
							if bQ(W)then 
								Z(W==hQ and dQ(O)or BQ());
								HQ(Z,nil,ji,O);
							end;
						end);
					end;
					F(Pi,function(O)
						local Z,W=Pi.AbsolutePosition,Pi.AbsoluteSize;
						KQ:sethsv(KQ.h,E((O.X-Z.X)/W.X,0,1),1-E((O.Y-Z.Y)/W.Y,0,1));
					end);
					F(i,function(O)
						local Z,i=vi.AbsolutePosition,vi.AbsoluteSize;
						KQ:sethsv(E((O.X-Z.X)/i.X,0,0.9999),KQ.s,KQ.v);
					end);
					F(c,function(F)
						local O,Z=n.AbsolutePosition,n.AbsoluteSize;
						KQ:sethsv(KQ.h,KQ.s,KQ.v,E((F.X-O.X)/Z.X,0,1));
					end);
					local F=KQ:rw();
					ai(F,true);
					ji.onclose=function()
						KQ.pu=nil;
						KQ.pp=nil;
						ai(F,false);
					end;
					KQ.pu();
					NQ,c=j.sw.AbsolutePosition,j.sw.AbsoluteSize;
					uQ(ji,NQ.X+c.X+10,NQ.Y-8);
				end;
				local F=setmetatable({},R);
				F.__index=F;
				ci.keybind=function(c,n)
					local O=n or{};
					local n=xQ(F,c,O,"kbd");
					local j=O.default;
					j=if typeof(j)=="EnumItem"then j.Name else j;
					j=if j=="None"then nil else j;
					n.val=j;
					n.lo=1000000;
					local Z,Z,i=ni(n,c);
					local W=QQ("TextButton",{Size=l(0,20),AutomaticSize=p,TextSize=11,BackgroundColor3=sQ,BackgroundTransparency=ZQ.ctl,LayoutOrder=n.lo,Parent=i});
					SQ(W,5);
					eQ(W,8,8,0,0);
					QQ("UISizeConstraint",{MinSize=s(44,20),Parent=W});
					n.ks=JQ(W,ZQ.ctle);
					n.b=W;
					n.ctl=W;
					_i(W,c.pop,"BackgroundTransparency",ZQ.ctl,ZQ.ctlh);
					local function c()
						if kQ.eat~=n then 
							if not(n.dis)then 
								n:listen();
							end;
						end;
					end;
					GQ(W.MouseButton1Click,c);
					GQ(Z.MouseButton1Click,c);
					GQ(W.MouseButton2Click,function()
						if kQ.eat~=n then 
							if not(n.dis)then 
								if not(O.nonone)then 
									n:setkey(nil);
								end;
							end;
						end;
					end);
					if j then 
						if not(n.tmp)then 
							Fi(n,j);
						end;
					end;
					n:draw();
					mi(n);
					return n;
				end;
				F.listen=function(c)
					local n=kQ.listen;
					if n then 
						if n~=c then 
							n.lst=false;
							n:draw();
						end;
					end;
					kQ.listen=c;
					c.lst=true;
					c:draw();
				end;
				F.setkey=function(c,n,O)
					c.lst=false;
					if kQ.listen==c then 
						kQ.listen=nil;
					end;
					if n==nil then 
						if c.o.nonone then 
							c:draw();
							return c;
						end;
					end;
					if n==c.val then 
						c:draw();
						return c;
					end;
					if c.val then 
						if not(c.tmp)then 
							xi(c,c.val);
						end;
					end;
					c.val=n;
					if n then 
						if not(c.tmp)then 
							Fi(c,n);
						end;
					end;
					c:draw();
					c:fire(O);
					return c;
				end;
				F.set=function(c,n)
					return c:setkey(n);
				end;
				F.ser=function(c)
					return c.val or"None";
				end;
				F.unser=function(c,c)
					if c=="None"then 
						return nil;
					end;
					return c;
				end;
				F.load=function(c,n)
					if n==nil then 
						c:setkey(nil);
					elseif n=="None"then 
						c:setkey(nil);
					elseif type(n)=="string"then 
						c:setkey(n);
					end;
				end;
				F.bdown=function(c)
					local n=c.o.onpress;
					if n then 
						if not(c.dis)then 
							k(n,c.val);
						end;
					end;
				end;
				F.bup=function(c)
					local n=c.o.onrelease;
					if n then 
						if not(c.dis)then 
							k(n,c.val);
						end;
					end;
				end;
				F.down=function(c)
					local n=c.val;
					if not n then 
						return false;
					end;
					if Gi[n]then 
						c=Enum.UserInputType[n];
						return z:IsMouseButtonPressed(c);
					end;
					local c,O=pcall(function()
						return Enum.KeyCode[n];
					end);
					return c and z:IsKeyDown(O)or false;
				end;
				F.draw=function(F)
					local c,n=F.b,F.lst==true;
					c.Text=n and"..."or(vQ(F.val)or"none");
					w(c,{TextColor3=F.dis and tQ.faint or(n and tQ.acc or(F.val and tQ.txt or tQ.dim))},0.12,gQ);
					w(F.ks,{Color=n and tQ.acc or sQ,Transparency=n and 0.5 or ZQ.ctle},0.14,gQ);
					if F.lbl then 
						F.lbl.TextColor3=F.dis and tQ.faint or tQ.txt;
					end;
					if F.lsh~=n then 
						F.lsh=n;
						ai(F.row,n);
					end;
				end;
				local F=setmetatable({},R);
				F.__index=F;
				ci.input=function(c,n)
					local O=n or{};
					local n=xQ(F,c,O,"inp");
					n.val=tostring(O.default or"");
					local j;
					if n.name~=""then 
						n.lo=1000000;
						local Z,Z,i=ni(n,c);
						j=QQ("TextBox",{Size=l(O.w or 140,22),BackgroundColor3=sQ,BackgroundTransparency=ZQ.ctl,Text=n.val,TextSize=13,PlaceholderText=O.placeholder or"",TextTruncate=UQ,ClipsDescendants=true,LayoutOrder=n.lo,Parent=i},{PlaceholderColor3="dim"});
						SQ(j,5);
						eQ(j,8,8,0,0);
						n.sk=JQ(j,ZQ.ctle);
						GQ(Z.MouseButton1Click,function()
							if not(n.dis)then 
								j:CaptureFocus();
							end;
						end);
					else 
						local Z=c:row(30);
						n.row=Z;
						local c=QQ("TextBox",{Position=l(12,0),Size=f(1,-24,1,0),Text=n.val,TextSize=13,PlaceholderText=O.placeholder or"",TextTruncate=UQ,ClipsDescendants=true,ZIndex=2,Parent=Z},{PlaceholderColor3="dim"});
						j=c;
					end;
					n.b=j;
					n.ctl=j;
					GQ(j.Focused,function()
						n.foc=true;
						ai(n.row,true);
						if n.sk then 
							w(n.sk,{Color=tQ.acc,Transparency=0.5},0.14,gQ);
						end;
					end);
					GQ(j.FocusLost,function(c)
						if n.foc then 
							n.foc=false;
							ai(n.row,false);
						end;
						if n.sk then 
							w(n.sk,{Color=sQ,Transparency=ZQ.ctle},0.14,gQ);
						end;
						n:set(j.Text);
						if c then 
							if O.onenter then 
								k(O.onenter,n.val);
							end;
						end;
					end);
					if O.live then 
						GQ(j:GetPropertyChangedSignal("Text"),function()
							if j:IsFocused()then 
								if j.Text~=n.val then 
									n.val=j.Text;
									n:fire();
								end;
							end;
						end);
					end;
					n:draw();
					mi(n);
					return n;
				end;
				F.set=function(c,n,O)
					n=tostring(n or"");
					local j=c.o.max;
					n=if j then(L(n,1,j))else n;
					if c.b.Text~=n then 
						c.b.Text=n;
					end;
					if n==c.val then 
						return c;
					end;
					c.val=n;
					c:fire(O);
					return c;
				end;
				F.load=function(c,n)
					if type(n)=="string"then 
						c:set(n);
					end;
				end;
				F.draw=function(c)
					c.b.TextColor3=c.dis and tQ.faint or tQ.txt;
					c.b.TextEditable=not c.dis;
					if c.lbl then 
						c.lbl.TextColor3=c.dis and tQ.faint or tQ.txt;
					end;
				end;
				F.focus=function(F)
					F.b:CaptureFocus();
					return F;
				end;
				local F=setmetatable({},R);
				F.__index=F;
				local c={ghost={tc="txt",ic="sub"},primary={tc="acc",ic="acc"},danger={tc="bad",ic="bad"}};
				ci.button=function(n,O)
					O=O or{};
					local j=xQ(F,n,O,"btn");
					local Z,i=c[O.style or"ghost"]or c.ghost,n:free();
					j.row=i;
					local c=ZQ.card;
					local W=QQ("TextButton",{Size=f(1,0,0,O.h or(n.pop and 28 or 30)),BackgroundColor3=sQ,BackgroundTransparency=c,Parent=i});
					SQ(W,7);
					JQ(W,ZQ.edge);
					i=QQ("Frame",{AnchorPoint=s(0.5,0.5),Position=g(0.5,0.5),Size=l(0,20),AutomaticSize=p,Parent=W});
					IQ(i,7);
					if O.icon then 
						j.ic=QQ("ImageLabel",{Size=l(12,12),Image=XQ(O.icon),LayoutOrder=1,Parent=i},{ImageColor3=Z.ic});
					end;
					j.t=QQ("TextLabel",{Size=l(0,20),AutomaticSize=p,Text=j.name,TextSize=13,LayoutOrder=2,Parent=i},{TextColor3=Z.tc});
					j.b=W;
					j.vr=Z;
					_i(W,n.pop,"BackgroundTransparency",c,0.94);
					GQ(W.MouseButton1Click,function()
						if not(j.dis)then 
							if j.cb then 
								k(j.cb);
							end;
						end;
					end);
					j:draw();
					return j;
				end;
				F.draw=function(c)
					c.t.TextTransparency=c.dis and 0.55 or 0;
					if c.ic then 
						c.ic.ImageTransparency=c.dis and 0.55 or 0;
					end;
				end;
				F.press=function(c)
					if c.cb then 
						k(c.cb);
					end;
				end;
				F.settext=function(F,c)
					F.name=tostring(c or"");
					F.t.Text=F.name;
					return F;
				end;
				local F=setmetatable({},R);
				F.__index=F;
				ci.label=function(c,n)
					n=(if type(n)=="string"then{text=n}else n)or{};
					local O,j=xQ(F,c,n,"lbl"),c:row(n.h or 30,true);
					j.AutomaticSize=D;
					O.row=j;
					c=QQ("Frame",{Size=f(1,0,0,0),AutomaticSize=D,Parent=j});
					eQ(c,12,12,8,8);
					O.l=QQ("TextLabel",{Size=f(1,0,0,14),AutomaticSize=D,TextWrapped=true,RichText=n.rich==true,TextSize=13,TextXAlignment=n.center and b.Center or b.Left,Text=O.name,Parent=c},{TextColor3=n.bright and"sub"or"dim"});
					return O;
				end;
				F.settext=function(F,c)
					F.name=tostring(c or"");
					F.l.Text=F.name;
					return F;
				end;
				local F=setmetatable({},R);
				F.__index=F;
				local function c(n)
					if type(n)=="table"then 
						local O=n.value;
						O=if O==nil then n.name else O;
						return O,tostring(n.name or O),n.image,n.crop==true;
					end;
					return n,tostring(n),nil,false;
				end;
				local function n(O,j)
					local Z=QQ("TextButton",{Size=l(100,100),BackgroundColor3=sQ,BackgroundTransparency=ZQ.card,LayoutOrder=j,Parent=O.gr});
					SQ(Z,7);
					local j={b=Z,sk=JQ(Z,ZQ.edge),im=QQ("ImageLabel",{AnchorPoint=s(0.5,0),Position=f(0.5,0,0,7),Size=f(1,-14,1,-34),Parent=Z}),tl=QQ("TextLabel",{AnchorPoint=s(0,1),Position=f(0,8,1,-7),Size=f(1,-16,0,16),FontFace=LQ.m,TextSize=12,TextXAlignment=b.Center,TextTruncate=UQ,TextColor3=tQ.sub,Parent=Z}),h=false};
					Ri(Z,O.c.pop,function()
						j.h=true;
						O:paint(j,true);
					end,function()
						j.h=false;
						O:paint(j,true);
					end);
					GQ(Z.MouseButton1Click,function()
						if not(O.dis)then 
							if j.v~=nil then 
								O:set(j.v);
							end;
						end;
					end);
					return j;
				end;
				ci.cards=function(O,j)
					j=j or{};
					local Z=xQ(F,O,j,"crd");
					Z.cols=E(P(tonumber(j.cols)or 3),1,6);
					Z.gap=6;
					Z.ratio=tonumber(j.ratio)or 0.75;
					Z.pool={};
					Z.items={};
					Z.idx={};
					Z.val=j.default;
					local i=O:free();
					Z.row=i;
					O=QQ("Frame",{Size=f(1,0,0,0),AutomaticSize=D,Parent=i});
					Z.gr=O;
					Z.grid=QQ("UIGridLayout",{CellPadding=l(Z.gap,Z.gap),CellSize=l(100,100),FillDirectionMaxCells=Z.cols,SortOrder=Enum.SortOrder.LayoutOrder,Parent=O});
					GQ(O:GetPropertyChangedSignal("AbsoluteSize"),function()
						Z:fit();
					end);
					Z:setvalues(j.values,true);
					if Z.val==nil then 
						if Z.items[1]then 
							Z.val=Z.items[1].v;
						end;
					end;
					Z:fit();
					Z:draw();
					mi(Z);
					return Z;
				end;
				F.fit=function(O)
					local j=O.gr.AbsoluteSize.X/nQ();
					if j<=0 then 
						return;
					end;
					local Z=O.cols;
					local i=P((j-O.gap*(Z-1))/Z);
					Z=P((i-14)*O.ratio+34+0.5);
					if O.cw~=i or O.ch~=Z then 
						O.cw=i;
						O.ch=Z;
						O.grid.CellSize=l(i,Z);
					end;
				end;
				F.paint=function(O,j,Z)
					local i,W=j.v~=nil and j.v==O.val,O.dis;
					local O,KQ,NQ,vQ,Ni,Gi=i and tQ.acc or sQ,i and 0.9 or(j.h and not W and ZQ.ctlh or ZQ.card),i and tQ.acc or sQ,i and 0.35 or ZQ.edge,W and tQ.faint or(i and tQ.txt or(j.h and tQ.txt or tQ.sub)),W and 0.55 or 0;
					if Z then 
						w(j.b,{BackgroundColor3=O,BackgroundTransparency=KQ},0.14,gQ);
						w(j.sk,{Color=NQ,Transparency=vQ},0.14,gQ);
						w(j.tl,{TextColor3=Ni},0.14,gQ);
						w(j.im,{ImageTransparency=Gi},0.14,gQ);
					else 
						j.b.BackgroundColor3,j.b.BackgroundTransparency=O,KQ;
						j.sk.Color,j.sk.Transparency=NQ,vQ;
						j.tl.TextColor3=Ni;
						j.im.ImageTransparency=Gi;
					end;
				end;
				F.draw=function(O)
					local j=O.pool;
					for Z=1,#j,1 do 
						local i=j[Z];
						if i.v~=nil then 
							O:paint(i,true);
						end;
					end;
				end;
				F.setvalues=function(O,j,Z)
					local i,W,KQ={},{},O.pool;
					if type(j)=="table"then 
						for NQ=1,#j,1 do 
							local vQ,Ni,Gi,mi=c(j[NQ]);
							if vQ~=nil then 
								if W[vQ]==nil then 
									NQ=#i+1;
									i[NQ]={v=vQ,t=Ni,img=Gi,crop=mi};
									W[vQ]=NQ;
								end;
							end;
						end;
					end;
					O.items=i;
					O.idx=W;
					for c=1,#i,1 do 
						j=KQ[c];
						if j then 
						else 
							j=n(O,c);
							KQ[c]=j;
						end;
						local n=i[c];
						j.v=n.v;
						if j.t~=n.t then 
							j.t=n.t;
							j.tl.Text=n.t;
						end;
						c=n.img or"";
						if j.img~=c then 
							j.img=c;
							j.im.Image=c;
						end;
						c=n.crop and Enum.ScaleType.Crop or Enum.ScaleType.Fit;
						if j.im.ScaleType~=c then 
							j.im.ScaleType=c;
						end;
						j.b.Visible=true;
						O:paint(j,false);
					end;
					for c=#i+1,#KQ,1 do 
						local n=KQ[c];
						n.v=nil;
						n.h=false;
						n.b.Visible=false;
					end;
					if not(Z)then 
						if O.val~=nil then 
							if W[O.val]==nil then 
								KQ=i[1];
								O.val=KQ and KQ.v or nil;
								O:draw();
								O:fire();
							end;
						end;
					end;
					return O;
				end;
				F.set=function(c,n,O)
					if n~=nil then 
						if c.idx[n]==nil then 
							return c;
						end;
					end;
					if c.val==n then 
						return c;
					end;
					c.val=n;
					c:draw();
					c:fire(O);
					return c;
				end;
				F.load=function(F,c)
					if c~=nil then 
						F:set(c);
					end;
				end;
				local F=setmetatable({},R);
				F.__index=F;
				ci.submenu=function(R,c)
					c=(if type(c)=="string"then{name=c}else c)or{};
					local n=xQ(F,R,c,"sub");
					n.lo=1000000;
					local O,j,Z=ni(n,R);
					n.ch=QQ("ImageLabel",{Size=l(12,12),Image=XQ("right"),LayoutOrder=n.lo,Parent=Z},{ImageColor3="dim"});
					local Z=ri({w=c.w,keep=true,anchor=O,par=R.pop,tab=R.tab,tmp=R.tmp,title=c.title});
					Z.owner=n;
					Z.c.page,Z.c.sec=R.page,R.sec;
					n.sp=Z;
					GQ(j.MouseButton1Click,function()
						if n.dis then 
							return;
						end;
						if Z.isopen then 
							t(Z);
							return;
						end;
						ai(O,true);
						w(n.ch,{ImageColor3=tQ.txt},0.12,gQ);
						function Z.onclose()
							ai(O,false);
							w(n.ch,{ImageColor3=tQ.dim},0.12,gQ);
						end;
						if Z.aw then 
							Z:fitw();
						end;
						local t,c,j,i,W=nQ(),O.AbsolutePosition,O.AbsoluteSize,kQ.probe.AbsolutePosition,kQ.gui.AbsoluteSize;
						local O,KQ,NQ=Z.w*t,c.X,c.X+j.X;
						if R.pop then 
							j=R.pop.frame;
							KQ,NQ=j.AbsolutePosition.X,j.AbsolutePosition.X+j.AbsoluteSize.X;
						else 
						end;
						j=NQ+8*t;
						uQ(Z,if j+O>i.X+W.X-6 then KQ-8*t-O else j,c.Y-6*t);
					end);
					n:draw();
					return Z.c,n;
				end;
				ci.menu=ci.submenu;
				F.draw=function(R)
					if R.lbl then 
						R.lbl.TextColor3=R.dis and tQ.faint or tQ.txt;
					end;
				end;
				local R={};
				R.__index=R;
				local function F(t,c,n,O,j)
					local Z=#c;
					local i=setmetatable({i=n or 1,b={},cb=O,n=Z},R);
					n=j~=nil;
					O=QQ("Frame",{Size=f(1,0,0,30),BackgroundColor3=sQ,BackgroundTransparency=n and ZQ.pfil or ZQ.card,Parent=t});
					SQ(O,n and 8 or 7);
					if not n then 
						JQ(O,ZQ.edge);
					end;
					eQ(O,3,3,3,3);
					i.hl=QQ("Frame",{Size=f(1/Z,0,1,0),BackgroundColor3=sQ,BackgroundTransparency=n and 0.935 or ZQ.tab,Parent=O});
					SQ(i.hl,n and 6 or 5);
					t=QQ("Frame",{Size=g(1,1),ZIndex=2,Parent=O});
					IQ(t,0);
					i.f=O;
					for n=1,Z,1 do 
						local O=QQ("TextButton",{Size=f(1/Z,0,1,0),Text=c[n],TextSize=13,LayoutOrder=n,ZIndex=2,Parent=t},{TextColor3="dim"});
						i.b[n]=O;
						GQ(O.MouseButton1Click,function()
							i:set(n,true);
						end);
						Ri(O,j,function()
							if i.i~=n then 
								w(O,{TextColor3=tQ.sub},0.1,gQ);
							end;
						end,function()
							if i.i~=n then 
								w(O,{TextColor3=tQ.dim},0.1,gQ);
							end;
						end);
					end;
					i:paint(false);
					i:place(false);
					return i;
				end;
				R.place=function(t,c)
					local n=g((t.i-1)/t.n,0);
					if c then 
						w(t.hl,{Position=n},0.22);
					else 
						t.hl.Position=n;
					end;
				end;
				R.paint=function(t,c)
					for n=1,#t.b,1 do 
						local O,j=n==t.i,t.b[n];
						j.FontFace=O and LQ.b or LQ.s;
						n=O and tQ.txt or tQ.dim;
						if c then 
							w(j,{TextColor3=n},0.14,gQ);
						else 
							j.TextColor3=n;
						end;
					end;
				end;
				R.set=function(R,t,c)
					if t==R.i then 
						return;
					elseif not(R.b[t])then 
						return;
					end;
					R.i=t;
					R:paint(true);
					R:place(true);
					if R.cb then 
						R.cb(t,c);
					end;
				end;
				ci.subtabs=function(R,t,c)
					local n=c or{};
					local c,O=R:free(),table.create(#t);
					local j=F(c,t,n.default or 1,function(F,Z)
						_Q(R.pop);
						for i=1,#O,1 do 
							if i~=F then 
								O[i].frame.Visible=false;
							end;
						end;
						fi(O[F].frame,true,0.2);
						if Z then 
							if n.cb then 
								k(n.cb,F,t[F]);
							end;
						end;
					end,R.pop);
					for F=1,#t,1 do 
						R.n=R.n+1;
						c=QQ("Frame",{Size=f(1,0,0,0),AutomaticSize=D,LayoutOrder=R.n,Visible=F==j.i,Parent=R.frame});
						MQ(c,6);
						local t=VQ(c,R.tab,R.pop);
						t.tmp,t.page,t.sec=R.tmp,R.page,R.sec;
						t.sub={s=j,i=F,up=R.sub};
						O[F]=t;
					end;
					R.cb=nil;
					return O;
				end;
				DQ=function(R)
					if R.tmp then 
						return;
					elseif R.dead then 
						return;
					elseif kQ.dead then 
						return;
					elseif kQ.eat then 
						return;
					end;
					local F=R.ind;
					local t=R.bnd;
					if not F and not t then 
						return;
					end;
					local c=ri({tmp=true,par=R.c and R.c.pop,title=R.name});
					local n,O,j,Z,i,W=c.c;
					if t then 
						i=n:keybind({name="Key",icon="keyboard",default=t.key,cb=function(KQ)
							if KQ then 
								if not(t.key)then 
									if Z then 
										if t.v==R.val then 
											R:setbv(R.val>=R.max and R.min or R.max);
											Z:set(t.v,true);
										end;
									end;
								end;
							end;
							if KQ then 
								if not(t.key)then 
									if F then 
										if not(F.on)then 
											F.on=true;
											if O then 
												O:set(true,true);
											end;
										end;
									end;
								end;
							end;
							R:setbind(KQ);
						end});
						n:dropdown({name="Mode",icon="refresh",values={"Hold","Toggle"},default=t.mode=="hold"and"Hold"or"Toggle",w=96,cb=function(KQ)
							R:setbind(t.key,KQ=="Hold"and"hold"or"toggle");
						end});
						if R.kind=="sld"then 
							Z=n:slider({name="Value",icon="sliders",min=R.min,max=R.max,dec=R.dec,step=R.step,suffix=R.suf,zero=R.zero,fmt=R.o.fmt,sw=56,default=t.v,cb=function(Z)
								R:setbv(Z);
							end});
						else 
						end;
						W=i;
					else 
						W=i;
					end;
					local Z;
					if F then 
						n:brk();
						O=n:toggle({name="Show in list",icon="eye",default=F.on,cb=function(i)
							F.on=i;
							pQ();
						end});
						j=n:input({name="List name",icon="pencil",placeholder=R.name,default=F.name,w=104,cb=function(i)
							F.name=i;
							pQ();
						end});
						Z=j;
					else 
						Z=j;
					end;
					c:hbtn("trash","bad",function()
						if t then 
							R:setbind(nil);
							if W then 
								W:setkey(nil,true);
							end;
						end;
						if F then 
							F.on=false;
							F.name="";
							if O then 
								O:set(false,true);
							end;
							if Z then 
								Z:set("",true);
							end;
						end;
						pQ();
					end);
					local F=R:rw();
					ai(F,true);
					c.onclose=function()
						ai(F,false);
					end;
					n=BQ();
					uQ(c,n.X+4,n.Y+4);
				end;end;
			local R;
				local F,t,c,n,O,j,Z,i,W,KQ={"User","FPS","Ping","CPU","RAM","Time"};
				do 
				local _Q=Font.new("rbxasset://fonts/families/SourceSansPro.json");
				local NQ,uQ=h(12,20,25),0.686274528503418;
				local xQ=h(210,220,230);
				local vQ=h(20,20,20);
				local function h(DQ)
					return(Q(Q(Q(Q(DQ,"<[^>]->",""),"&lt;","<"),"&gt;",">"),"&amp;","&"));
				end;
				local function DQ(Ni,ri)
					local Gi=QQ("TextLabel",{Position=l(1,1),Size=g(1,1),Text=Ni.RichText and h(Ni.Text)or Ni.Text,FontFace=Ni.FontFace,TextSize=Ni.TextSize,TextXAlignment=Ni.TextXAlignment,TextColor3=CQ,TextTransparency=ri or 0.2,ZIndex=Ni.ZIndex,Parent=Ni});
					local ri=QQ("TextLabel",{Size=g(1,1),Text=Ni.Text,RichText=Ni.RichText,FontFace=Ni.FontFace,TextSize=Ni.TextSize,TextXAlignment=Ni.TextXAlignment,TextColor3=Ni.TextColor3,ZIndex=Ni.ZIndex+1,Parent=Ni});
					Ni.TextTransparency=1;
					GQ(Ni:GetPropertyChangedSignal("Text"),function()
						ri.Text=Ni.Text;
						Gi.Text=Ni.RichText and h(Ni.Text)or Ni.Text;
					end);
					GQ(Ni:GetPropertyChangedSignal("TextColor3"),function()
						ri.TextColor3=Ni.TextColor3;
					end);
					return Ni,ri,Gi;
				end;
				local function h(Ni,ri)
					Ni.FontFace=_Q;
					Ni.TextSize=16;
					if Ni.AutomaticSize==nil then 
						Ni.AutomaticSize=V;
					end;
					if Ni.TextColor3==nil then 
						if not(ri)then 
							Ni.TextColor3=sQ;
						end;
					end;
					return DQ(QQ("TextLabel",Ni,ri),0.15);
				end;
				local function _Q(DQ,Ni)
					local ri=QQ("Frame",{Size=l(25,14),LayoutOrder=Ni,Parent=DQ});
					QQ("Frame",{AnchorPoint=s(0.5,0.5),Position=g(0.5,0.5),Size=l(1,14),BackgroundColor3=sQ,BackgroundTransparency=0.392,Parent=ri});
					return ri;
				end;
				local function DQ(Ni,ri,Gi,ai,mi,ci)
					return QQ("ImageLabel",{Size=l(mi,mi),Image=XQ(ri),ImageTransparency=ci,LayoutOrder=Gi,Parent=Ni},ai and{ImageColor3=ai}or nil);
				end;
				local function Ni(ri,Gi,ai)
					return QQ("Frame",{Size=l(Gi,1),LayoutOrder=ai,Parent=ri});
				end;
				local function ri(Gi,ai,mi)
					local ci=QQ("ImageLabel",{Size=l(18,18),Image="rbxthumb://type=AvatarHeadShot&id="..ai.."&w=48&h=48",ScaleType=Enum.ScaleType.Crop,BackgroundColor3=vQ,BackgroundTransparency=0,LayoutOrder=mi,Parent=Gi});
					AQ(ci);
					return ci;
				end;
				local function vQ(Gi,ai,mi)
					local ci,ni=pcall(Instance.new,"UIShadow");
					if ci then 
						if ni then 
							ni.BlurRadius=u(0,8);
							ni.Spread=l(2,2);
							ni.Transparency=0.5;
							ni.Parent=ai;
							return;
						end;
					end;
					ai=mi and jQ.pshadow or jQ.bshadow;
					if ai then 
						QQ("ImageLabel",{Image=ai,ScaleType=Enum.ScaleType.Slice,SliceCenter=mi and Rect.new(31,0,32,61)or Rect.new(24,24,28,28),Position=l(-14,-14),Size=mi and f(1,28,0,62)or f(1,28,1,28),ZIndex=0,Parent=Gi});
					end;
				end;
				local function u(jQ,Gi,ai,mi)
					local ci=QQ("Frame",{Size=l(0,34),LayoutOrder=ai or 0,Parent=jQ});
					jQ=QQ("Frame",{Size=g(1,1),BackgroundColor3=NQ,BackgroundTransparency=uQ,ZIndex=1,Parent=ci});
					if Gi then 
						AQ(jQ);
					else 
						SQ(jQ,17);
					end;
					vQ(ci,jQ,Gi);
					local NQ=QQ("Frame",{AnchorPoint=s(0,Gi and 0.5 or 0),Position=g(0,Gi and 0.5 or 0),Size=mi and f(1,0,0,0)or l(0,0),AutomaticSize=mi and D or V,ZIndex=2,Parent=ci});
					eQ(NQ,12,12,8,8);
					local function uQ()
						local jQ=NQ.AbsoluteSize;
						si(ci,mi and f(1,0,0,jQ.Y)or l(jQ.X,Gi and T(jQ.Y,34)or jQ.Y));
					end;
					GQ(NQ:GetPropertyChangedSignal("AbsoluteSize"),uQ);
					uQ();
					return ci,NQ,uQ;
				end;
				local function NQ(uQ,jQ,vQ)
					local Gi=QQ("Frame",{Size=f(1,0,0,20),LayoutOrder=0,Parent=uQ});
					IQ(Gi,0);
					DQ(Gi,jQ,1,"acc",18,0.392);
					Ni(Gi,8,2);
					h({Text=vQ,LayoutOrder=3,Parent=Gi});
					vQ=QQ("Frame",{Size=f(1,0,0,10),LayoutOrder=1,Parent=uQ});
					QQ("Frame",{AnchorPoint=s(0.5,0.5),Position=g(0.5,0.5),Size=f(1,0,0,1),BackgroundColor3=sQ,BackgroundTransparency=0.75,Parent=vQ});
					vQ=QQ("Frame",{Size=f(1,0,0,0),AutomaticSize=D,LayoutOrder=2,Parent=uQ});
					MQ(vQ,4);
					return vQ;
				end;
				t={on=true,rows={},q=false};
				local function uQ(jQ)
					local vQ=jQ.kind;
					if vQ=="tgl"then 
						local Gi=jQ:eff();
						return Gi and"ON"or"OFF",Gi and tQ.acc or xQ;
					elseif vQ=="sld"then 
						return jQ:fmtv(jQ:eff()),jQ.bnd.act and tQ.acc or xQ;
					elseif vQ=="drp"then 
						return jQ:text(),xQ;
					end;
					return"",xQ;
				end;
				local function jQ()
					local vQ=t.f;
					if vQ then 
						if kQ.dead then 
							return;
						end;
					else 
						return;
					end;
					local Gi,ai,mi,ci,ni=t.rows,{},iQ.els,0,0;
					for Oi=1,#mi,1 do 
						local ji=mi[Oi];
						Oi=ji.ind;
						if Oi and not ji.dead and not ji.dis and(Oi.on or ji.bnd and ji.bnd.key)then 
							ci+=1;
							ai[ji]=true;
							local mi=Gi[ji];
							if mi then 
							else 
								local Ei=QQ("Frame",{Size=f(1,0,0,20),Parent=vQ});
								local vQ,Pi,Ti=h({Size=l(0,20),AutomaticSize=p,TextColor3=xQ,Parent=Ei});
								local Yi,vi,Zi=h({AnchorPoint=s(1,0),Position=g(1,0),Size=l(0,20),AutomaticSize=p,TextXAlignment=b.Right,TextColor3=xQ,Parent=Ei});
								mi={f=Ei,n=vQ,v=Yi};
								Gi[ji]=mi;
								Pi.TextTransparency=1;
								Ti.TextTransparency=1;
								vi.TextTransparency=1;
								Zi.TextTransparency=1;
								w(Pi,{TextTransparency=0},0.22,gQ);
								w(vi,{TextTransparency=0},0.22,gQ);
								w(Ti,{TextTransparency=0.15},0.22,gQ);
								w(Zi,{TextTransparency=0.15},0.22,gQ);
								GQ(mi.n:GetPropertyChangedSignal("AbsoluteSize"),pQ);
								GQ(mi.v:GetPropertyChangedSignal("AbsoluteSize"),pQ);
							end;
							mi.f.LayoutOrder=10+ci;
							mi.n.Text=Oi.name~=""and Oi.name or ji.name;
							local vQ,Oi=uQ(ji);
							mi.v.Text=vQ;
							w(mi.v,{TextColor3=Oi},0.14,gQ);
							ni=T(ni,mi.n.AbsoluteSize.X+T(mi.v.AbsoluteSize.X,26)+2);
						else 
						end;
					end;
					for uQ,vQ in next,Gi,nil do 
						if not(ai[uQ])then 
							Gi[uQ]=nil;
							vQ.f:Destroy();
						end;
					end;
					Gi=t.g;
					si(Gi,l(24+T(132,P(ni+0.5)),0));
					zi(Gi,t.on and(kQ.open or ci>0));
				end;
				pQ=function()
					if t.q then 
						return;
					elseif t.f then 
						if kQ.dead then 
							return;
						end;
					else 
						return;
					end;
					t.q=true;
					d(function()
						t.q=false;
						jQ();
					end);
				end;
				local function uQ(jQ,vQ)
					local Gi=QQ("Frame",{Position=vQ,Size=l(156,0),AutomaticSize=D,Visible=false,Parent=jQ});
					jQ,vQ=u(Gi,false,0,true);
					MQ(vQ,0);
					t.g,t.f=Gi,NQ(vQ,"code","Keybinds");
					t.hh=QQ("TextButton",{Size=g(1,1),ZIndex=5,Visible=false,Parent=Gi});
					return Gi;
				end;
				c={on=true,use=false,rows={},list={},q=false};
				local function jQ()
					local vQ=c.f;
					if vQ then 
						if kQ.dead then 
							return;
						end;
					else 
						return;
					end;
					local Gi,ai,mi,ci,ni=c.rows,{},c.list,0,0;
					for Oi=1,#mi,1 do 
						local ji=mi[Oi];
						Oi=ji.id;
						if ai[Oi]then 
						else 
							ci+=1;
							ai[Oi]=true;
							local Ei=Gi[Oi];
							if Ei then 
							else 
								local Pi=QQ("Frame",{Size=f(1,0,0,20),Parent=vQ});
								IQ(Pi,0);
								local vQ=ri(Pi,Oi,1);
								Ni(Pi,8,2);
								local Ti,Yi,vi=h({Size=l(0,20),AutomaticSize=p,TextColor3=xQ,LayoutOrder=3,Parent=Pi});
								Ei={f=Pi,n=Ti};
								Gi[Oi]=Ei;
								vQ.ImageTransparency=1;
								vQ.BackgroundTransparency=1;
								Yi.TextTransparency=1;
								vi.TextTransparency=1;
								w(Yi,{TextTransparency=0},0.22,gQ);
								w(vi,{TextTransparency=0.15},0.22,gQ);
								w(vQ,{ImageTransparency=0,BackgroundTransparency=0},0.22,gQ);
								GQ(Ti:GetPropertyChangedSignal("AbsoluteSize"),R);
							end;
							Ei.f.LayoutOrder=10+ci;
							Ei.n.Text=ji.name;
							ni=T(ni,Ei.n.AbsoluteSize.X+26);
						end;
					end;
					for xQ,vQ in next,Gi,nil do 
						if not(ai[xQ])then 
							Gi[xQ]=nil;
							vQ.f:Destroy();
						end;
					end;
					si(c.g,l(24+T(132,P(ni+0.5)),0));
					mi,ai=c.g,c.use and c.on and(kQ.open or ci>0);
					zi(mi,ai);
				end;
				R=function()
					if c.q then 
						return;
					elseif c.f then 
						if kQ.dead then 
							return;
						end;
					else 
						return;
					end;
					c.q=true;
					d(function()
						c.q=false;
						jQ();
					end);
				end;
				local function xQ(jQ,vQ)
					local si=QQ("Frame",{AnchorPoint=s(1,0),Position=vQ,Size=l(156,0),AutomaticSize=D,Visible=false,Parent=jQ});
					vQ,jQ=u(si,false,0,true);
					MQ(jQ,0);
					c.g,c.f=si,NQ(jQ,"eye","Spectators");
					c.hh=QQ("TextButton",{Size=g(1,1),ZIndex=5,Visible=false,Parent=si});
					return si;
				end;
				iQ.spectators=function(NQ,jQ)
					NQ=c.list;
					e(NQ);
					if type(jQ)=="table"then 
						for vQ=1,#jQ,1 do 
							local si,Gi,ai=jQ[vQ];
							if typeof(si)=="Instance"and si:IsA("Player")then 
								Gi,ai=si.UserId,si.DisplayName;
							else 
								if type(si)=="table"then 
									Gi,ai=(tonumber(si.id)),si.name;
								else 
								end;
							end;
							if Gi then 
								if ai~=nil then 
									si,vQ=#NQ+1,{id=Gi};
									vQ.name,NQ[si]=tostring(ai),vQ;
								end;
							end;
						end;
					end;
					R();
				end;
				n={on=true,show={"User","FPS","Ping","RAM","Time"},title="polar",v={},n=0};
				local NQ={FPS="layers",Ping="wifi",CPU="cpu",RAM="ram",Time="clock"};
				local function jQ()
					local vQ,si=pcall(function()
						return m.PerformanceStats.CPU:GetValue();
					end);
					if(if vQ then type(si)~="number"else not vQ)or si<=0 then 
						vQ,si=pcall(function()
							return m.RenderCPUFrameTime*1000;
						end);
					else 
					end;
					if vQ then 
						if type(si)~="number"then 
							return nil;
						elseif si<=0 then 
							return nil;
						end;
					else 
						return nil;
					end;
					return E(P(si*T(kQ.fps or 60,1)/10+0.5),0,100);
				end;
				O=function()
					local vQ=n.nl;
					if not(vQ)then 
						return;
					end;
					vQ.Text=n.title;
					vQ=n.v;
					if vQ.User then 
						vQ.User.Text=N.Name;
					end;
					if vQ.FPS then 
						vQ.FPS.Text=tostring(kQ.fps or 0);
					end;
					if vQ.Ping then 
						local si,Gi=pcall(N.GetNetworkPing,N);
						vQ.Ping.Text=P((si and Gi or 0)*1000+0.5).."ms";
					end;
					if vQ.CPU then 
						local si=jQ();
						vQ.CPU.Text=si and si.."%"or"-";
					end;
					if vQ.RAM then 
						local jQ,si=pcall(m.GetTotalMemoryUsageMb,m);
						vQ.RAM.Text=(jQ and P(si+0.5)or 0).."mb";
					end;
					if vQ.Time then 
						vQ.Time.Text=os.date("%H:%M");
					end;
				end;
				j=function()
					local m=n.f;
					if not(m)then 
						return;
					end;
					local jQ=m:GetChildren();
					for vQ=1,#jQ,1 do 
						if jQ[vQ]:IsA("GuiObject")then 
							jQ[vQ]:Destroy();
						end;
					end;
					jQ={};
					n.v=jQ;
					local vQ=0;
					for si=1,#F,1 do 
						local Gi=F[si];
						if J(n.show,Gi)then 
							vQ+=1;
							if vQ>1 then 
								_Q(m,si*2-1);
							end;
							local ai=QQ("Frame",{Size=l(0,0),AutomaticSize=V,LayoutOrder=si*2,Parent=m});
							IQ(ai,0);
							if Gi=="User"then 
								ri(ai,N.UserId,1);
							else 
								DQ(ai,NQ[Gi],1,nil,14,0.392);
							end;
							Ni(ai,8,2);
							jQ[Gi]=h({LayoutOrder=3,Parent=ai});
						else 
						end;
					end;
					n.n=vQ;
					n.p2.Visible=vQ>0;
					O();
				end;
				local function N(m,NQ)
					local jQ=QQ("Frame",{AnchorPoint=s(1,0),Position=NQ,Size=l(0,0),AutomaticSize=V,Visible=false,Parent=m});
					m=QQ("Frame",{Size=l(0,0),AutomaticSize=V,Parent=jQ});
					IQ(m,10,H.Right);
					local vQ,vQ=u(m,true,1);
					IQ(vQ,0);
					DQ(vQ,"code",1,nil,18,0.392);
					Ni(vQ,8,2);
					n.nl=h({LayoutOrder=3,Parent=vQ});
					NQ,vQ=u(m,true,2);
					IQ(vQ,0);
					n.g,n.p2,n.f=jQ,NQ,vQ;
					n.hh=QQ("TextButton",{Size=g(1,1),ZIndex=10,Visible=false,Parent=jQ});
					j();
					return jQ;
				end;
				Z={on=true,n=0,l={}};
				local m={ok="ok",bad="bad",warn="warn"};
				local function NQ(jQ)
					local vQ=J(Z.l,jQ);
					if vQ then 
						y(Z.l,vQ);
					end;
					li(jQ);
				end;
				iQ.notify=function(y,jQ,vQ,li)
					y=Z.f;
					if y then 
						if kQ.dead then 
							return;
						elseif not(Z.on)then 
							return;
						end;
					else 
						return;
					end;
					Z.n=Z.n+1;
					local si,ri=m[vQ]or"acc",QQ("Frame",{Size=l(0,34),LayoutOrder=Z.n,Parent=y});
					local m,y,Gi=u(ri,true);
					m.Visible=false;
					IQ(y,0);
					DQ(y,"code",1,si,18,0.15);
					Ni(y,8,2);
					h({Text=kQ.brand or"polar",LayoutOrder=3,Parent=y},{TextColor3=si});
					_Q(y,4);
					h({Text=YQ(tostring(jQ),tQ.acc),RichText=true,LayoutOrder=5,Parent=y});
					Gi();
					ri.Size=l(y.AbsoluteSize.X,34);
					GQ(m:GetPropertyChangedSignal("AbsoluteSize"),function()
						ri.Size=l(m.AbsoluteSize.X,34);
					end);
					vQ=Z.l;
					vQ[#vQ+1]=ri;
					while#vQ>6 do 
						NQ(vQ[1]);
					end;
					fi(m,true,0.24,nil,true);
					B(li or 4,function()
						if ri.Parent then 
							if kQ.dead then 
								return;
							end;
						else 
							return;
						end;
						fi(m,false,0.3,nil,true,function()
							NQ(ri);
						end);
					end);
				end;
				iQ.log=function(h,u,m,y)
					return h:notify(u,m,y);
				end;
				i,W,KQ=uQ,N,xQ;end;
			local N={};
				N.__index=N;
				local function h(u,m,y,_Q)
					local NQ=QQ("Frame",{Size=g(1,1),Visible=false,Parent=u.frame});
					eQ(NQ,10,10,0,0);
					return setmetatable({tab=u,name=m,i=y,frame=NQ,sn=0,cols={},nc=E(P(tonumber(_Q and _Q.cols)or 2),1,4)},N);
				end;
				N.col=function(u,m)
					local y=u.cols;
					m=E(P(tonumber(m)or 1),1,4);
					if m>u.nc then 
						u.nc=m;
					end;
					local _Q=u.nc;
					if#y<_Q then 
						for NQ=#y+1,_Q,1 do 
							local uQ=QQ("ScrollingFrame",{ScrollBarThickness=0,Parent=u.frame});
							eQ(uQ,2,2,10,12);
							MQ(uQ,8);
							y[NQ]=uQ;
						end;
						for u=1,_Q,1 do 
							y[u].Position=f((u-1)/_Q,(u-1)*8/_Q,0,0);
							y[u].Size=f(1/_Q,-(_Q-1)*8/_Q,1,0);
						end;
					end;
					return y[m];
				end;
				N.section=function(u,m)
					m=(if type(m)=="string"then{name=m}else m)or{};
					local y=m.side;
					local _Q=u:col(tonumber(if y=="left"then 1 else if y=="right"then u.nc>2 and u.nc or 2 else if y=="center"then 2 else if y=="middle"then 2 else y)or 1);
					u.sn=u.sn+1;
					local y=QQ("Frame",{Size=f(1,0,0,0),AutomaticSize=D,LayoutOrder=u.sn,Parent=_Q});
					MQ(y,6);
					_Q=VQ(y,u.tab);
					_Q.page=u;
					_Q.sec={name=m.name or"",page=u,frame=y};
					if m.name then 
						if m.name~=""then 
							_Q.n=_Q.n+1;
							u=QQ("Frame",{Size=f(1,0,0,14),LayoutOrder=_Q.n,Parent=y});
							QQ("TextLabel",{Position=l(10,0),Size=f(1,-10,1,0),Text=m.name,FontFace=LQ.s,TextSize=12,TextTruncate=UQ,Parent=u},{TextColor3="dim"});
						end;
					end;
					return _Q;
				end;
				local u={};
				u.__index=u;
				u.pgdraw=function(m)
					local y=m.pages;
					local D=#y>1;
					for _Q=1,#y,1 do 
						local NQ=y[_Q];
						local y,_Q=NQ==m.pg,NQ.btn;
						_Q.Visible=D;
						_Q.FontFace=y and LQ.b or LQ.s;
						w(_Q,{TextColor3=y and tQ.txt or(NQ.hov and tQ.sub or tQ.dim)},0.14,gQ);
					end;
				end;
				u.page=function(m,y,D)
					if type(y)=="table"then 
						y,D=y.name,y;
					else 
					end;
					local _Q=m.pages;
					local NQ=h(m,y or"Main",#_Q+1,D);
					_Q[#_Q+1]=NQ;
					_Q=QQ("TextButton",{Size=l(0,40),AutomaticSize=p,Text=NQ.name,TextSize=13,LayoutOrder=NQ.i,Parent=m.tr},{TextColor3="dim"});
					NQ.btn=_Q;
					Ri(_Q,nil,function()
						NQ.hov=true;
						m:pgdraw();
					end,function()
						NQ.hov=false;
						m:pgdraw();
					end);
					GQ(_Q.MouseButton1Click,function()
						m:show(NQ.i);
					end);
					if not(m.pg)then 
						m.pg=NQ;
						NQ.frame.Visible=true;
					end;
					m:pgdraw();
					return NQ;
				end;
				u.show=function(h,m)
					local y=h.pages[m];
					if y then 
						if y==h.pg then 
							return;
						end;
					else 
						return;
					end;
					_();
					fi(h.pg.frame,false,0.12);
					h.pg=y;
					fi(y.frame,true,0.2,0.07);
					h:pgdraw();
				end;
				u.section=function(h,m)
					return(h.pages[1]or h:page("Main")):section(m);
				end;
				u.navdraw=function(h)
					local m=h.win.cur==h;
					local y=h.hov and not m;
					h.nl.FontFace=m and LQ.b or LQ.s;
					local D,_Q,NQ=h.ni,{},m and tQ.acc or(y and tQ.sub or tQ.dim);
					_Q.ImageColor3=NQ;
					w(D,_Q,0.14,gQ);
					D,NQ,_Q=h.nl,{},m and tQ.txt or(y and tQ.sub or tQ.dim);
					NQ.TextColor3=_Q;
					w(D,NQ,0.14,gQ);
				end;
				u.hc=function(h)
					local m=h.hcc;
					if m then 
					else 
						m=VQ(h.tl,h,nil);
						h.hcc=m;
					end;
					return m;
				end;
				u.tbdrop=function(h,m)
					m=m or{};
					m.noprof=true;
					h.tn=h.tn+1;
					m.par=h.tl;
					m.lo=h.tn;
					m.auto=true;
					m.h=m.h or 24;
					return h:hc():dropdown(m);
				end;
				local h={};
				h.__index=h;
				u.profile=function(m,y)
					y=y or{};
					local D=y.global or"Global";
					local _Q,NQ={D},y.items or{};
					for uQ=1,#NQ,1 do 
						if NQ[uQ]~=D then 
							_Q[#_Q+1]=NQ[uQ];
						end;
					end;
					local NQ=setmetatable({tab=m,items=_Q,g=D,data={},els={},id=y.id or y.flag or m.name},h);
					NQ.cur=J(_Q,y.default)and y.default or D;
					m.prof=NQ;
					NQ.idd=m:tbdrop({values=_Q,default=NQ.cur,cb=function(m)
						NQ:select(m);
					end});
					iQ.profs[#iQ.profs+1]=NQ;
					return NQ;
				end;
				h.store=function(m)
					local y=tostring(m.cur);
					local D=m.data[y];
					if D then 
					else 
						if not(m.dirty)then 
							if y~=m.g then 
								return;
							end;
						end;
						D={};
						m.data[y]=D;
					end;
					y=m.els;
					for _Q=1,#y,1 do 
						m=y[_Q];
						D[m.flag]=m:ser();
					end;
				end;
				h.apply=function(m)
					local y=tostring(m.cur);
					local D=m.data[y];
					D=if D==nil then if y~=m.g then m.data[m.g]else D else D;
					m.ld=true;
					y=m.els;
					for _Q=1,#y,1 do 
						local NQ=y[_Q];
						_Q=D and D[NQ.flag];
						NQ:load(if _Q==nil then NQ.def else _Q);
					end;
					m.ld=false;
					m.dirty=false;
					if m.cb then 
						k(m.cb,m.cur);
					end;
				end;
				h.select=function(m,y)
					if y==m.cur then 
						return;
					elseif not(J(m.items,y))then 
						return;
					end;
					m:store();
					m.cur=y;
					if m.idd.val~=y then 
						m.idd:set(y,true);
					end;
					m:apply();
				end;
				h.spread=function(m,y)
					local D=y.flag;
					for _Q,NQ in next,m.data,nil do 
						if _Q~=m.g then 
							NQ[D]=y:ser();
						end;
					end;
				end;
				h.get=function(m,y,D)
					local _Q=tostring(m.cur);
					D=D~=nil and tostring(D)or _Q;
					D=if _Q==m.g then m.g else if J(m.items,D)then D else m.g;
					if D==_Q then 
						return iQ.flags[y];
					end;
					_Q=m.data[D];
					if _Q==nil then 
						if D~=m.g then 
							return m:get(y,m.g);
						end;
					end;
					local m,D=iQ.fl[y],_Q and _Q[y];
					D=if D==nil then m and m.def else D;
					return if m then(m:unser(D))else D;
				end;
				h.ser=function(m)
					m:store();
					return{cur=m.cur,data=m.data};
				end;
				h.load=function(h,m)
					if type(m)~="table"then 
						return;
					end;
					h.data=type(m.data)=="table"and m.data or{};
					if m.cur~=nil then 
						if J(h.items,m.cur)then 
							h.cur=m.cur;
							h.idd:set(m.cur,true);
						end;
					end;
					h:apply();
				end;
				local h={};
				h.__index=h;
				h.group=function(m)
					return m;
				end;
				h.barhl=function(m,y)
					local D=m.cur;
					if not(D)then 
						return;
					end;
					local _Q=D.nb;
					if _Q.AbsoluteSize.X<=0 then 
						return;
					end;
					D=nQ();
					local NQ,uQ=(_Q.AbsolutePosition-m.bls.AbsolutePosition)/D,_Q.AbsoluteSize/D;
					_Q,D=l(NQ.X,NQ.Y),l(uQ.X,uQ.Y);
					if y then 
						w(m.bhl,{Position=_Q,Size=D},0.24);
					else 
						m.bhl.Position,m.bhl.Size=_Q,D;
					end;
				end;
				h.tab=function(m,y)
					y=(if type(y)=="string"then{name=y}else y)or{};
					m.nn=m.nn+1;
					local D=setmetatable({win=m,o=y,name=y.name or"Tab",pages={},tn=0},u);
					local _Q=QQ("TextButton",{Size=l(0,26),AutomaticSize=p,LayoutOrder=m.nn,ZIndex=4,Parent=m.bls});
					eQ(_Q,10,12,0,0);
					IQ(_Q,6);
					D.ni=QQ("ImageLabel",{Size=l(13,13),Image=XQ(y.icon or"misc"),LayoutOrder=1,ZIndex=4,Parent=_Q},{ImageColor3="dim"});
					D.nl=QQ("TextLabel",{Size=l(0,26),AutomaticSize=p,Text=D.name,TextSize=13,LayoutOrder=2,ZIndex=4,Parent=_Q},{TextColor3="dim"});
					D.nb=_Q;
					D.frame=QQ("Frame",{Size=g(1,1),Visible=false,Parent=m.body});
					D.tl=QQ("Frame",{Size=l(0,40),AutomaticSize=p,Visible=false,LayoutOrder=10+m.nn,Parent=m.tl});
					IQ(D.tl,8);
					D.tr=QQ("Frame",{Size=l(0,40),AutomaticSize=p,Visible=false,Parent=m.tr});
					IQ(D.tr,16,H.Right);
					Ri(_Q,nil,function()
						D.hov=true;
						D:navdraw();
					end,function()
						D.hov=false;
						D:navdraw();
					end);
					GQ(_Q.MouseButton1Click,function()
						m:select(D);
					end);
					GQ(_Q:GetPropertyChangedSignal("AbsoluteSize"),function()
						if m.cur==D then 
							m:barhl(true);
						end;
					end);
					_Q=m.tabs;
					_Q[#_Q+1]=D;
					if m.cur then 
						D:navdraw();
					else 
						m:select(D);
					end;
					return D;
				end;
				h.select=function(m,y)
					local D=m.cur;
					if D==y then 
						return;
					end;
					_();
					m.cur=y;
					if D then 
						fi(D.frame,false,0.12);
						D.tl.Visible=false;
						D.tr.Visible=false;
						D:navdraw();
					end;
					fi(y.tl,true,0.2);
					fi(y.tr,true,0.2);
					fi(y.frame,true,0.2,D and 0.07 or nil);
					y:navdraw();
					m:barhl(D~=nil);
					d(function()
						if m.cur==y then 
							m:barhl(D~=nil);
						end;
					end);
				end;
				h.toggle=function(m,y)
					iQ:toggle(y);
					return m;
				end;
				local function m()
				end;
				local y,D;
				do 
				y=function()
					return iQ.dir.."/configs";
				end;
				local function _Q(NQ)
					return y().."/"..NQ..".json";
				end;
				local function NQ(uQ)
					return L(S(Q(tostring(uQ or""),"[\\/:%*%?\"<>|]",""),"^%s*(.-)%s*$")or"",1,40);
				end;
				local function L()
					return os.date("%Y-%m-%d %H:%M");
				end;
				local function Q(uQ)
					if not(uQ)then 
						return nil;
					end;
					local xQ=gi(uQ);
					return{xQ.X.Scale,xQ.X.Offset,xQ.Y.Scale,xQ.Y.Offset};
				end;
				local function uQ(xQ)
					if type(xQ)=="table"then 
						if#xQ==4 then 
							return f(tonumber(xQ[1])or 0,tonumber(xQ[2])or 0,tonumber(xQ[3])or 0,tonumber(xQ[4])or 0);
						end;
					end;
					return nil;
				end;
				local function xQ()
					local jQ=kQ.hold;
					return{kbp=t and Q(t.g),wmp=n and Q(n.g),spp=c and Q(c.g),mob=Q(kQ.mob),size=jQ and{jQ.Size.X.Offset,jQ.Size.Y.Offset}or nil};
				end;
				local function Q(jQ)
					if type(jQ)~="table"then 
						return;
					end;
					local YQ=uQ(jQ.kbp);
					if YQ then 
						if t then 
							if t.g then 
								ui(t.g,YQ);
							end;
						end;
					end;
					YQ=uQ(jQ.wmp);
					if YQ then 
						if n then 
							if n.g then 
								ui(n.g,YQ);
							end;
						end;
					end;
					YQ=uQ(jQ.spp);
					if YQ then 
						if c then 
							if c.g then 
								ui(c.g,YQ);
							end;
						end;
					end;
					YQ=uQ(jQ.mob);
					if YQ then 
						if kQ.mob then 
							ui(kQ.mob,YQ);
						end;
					end;
					local uQ,YQ=jQ.size,kQ.hold;
					if YQ then 
						if type(uQ)=="table"then 
							if tonumber(uQ[1])then 
								if tonumber(uQ[2])then 
									YQ.Size=l(T(680,P(tonumber(uQ[1]))),T(400,P(tonumber(uQ[2]))));
								end;
							end;
						end;
					end;
					WQ();
				end;
				local function uQ()
					local jQ,YQ={flags={},binds={},inds={},profs={},ui=xQ()},iQ.profs;
					for xQ=1,#YQ,1 do 
						local vQ=YQ[xQ];
						jQ.profs[vQ.id]=vQ:ser();
					end;
					YQ=iQ.els;
					for xQ=1,#YQ,1 do 
						local vQ=YQ[xQ];
						xQ=vQ.flag;
						if xQ and vQ.o.nocfg then 
							jQ.flags[xQ]=vQ:ser();
						elseif xQ then 
							if not(vQ.prof)then 
								jQ.flags[xQ]=vQ:ser();
							end;
							local YQ=vQ.bnd;
							if YQ and(YQ.key or vQ.kind=="sld"and YQ.v~=vQ.val)then 
								jQ.binds[xQ]={k=YQ.key,m=YQ.mode,v=YQ.v};
							end;
							YQ=vQ.ind;
							if YQ and(YQ.on or YQ.name~="")then 
								jQ.inds[xQ]={on=YQ.on,n=YQ.name};
							end;
						end;
					end;
					return jQ;
				end;
				local function xQ(jQ)
					if type(jQ)~="table"then 
						return false;
					end;
					local YQ,vQ,DQ,Ni,fi=type(jQ.flags)=="table"and jQ.flags or{},type(jQ.binds)=="table"and jQ.binds or{},type(jQ.inds)=="table"and jQ.inds or{},type(jQ.profs)=="table"and jQ.profs or{},iQ.els;
					for li=1,#fi,1 do 
						local si=fi[li];
						li=si.flag;
						if li and si.o.nocfg then 
							local ri=YQ[li];
							if ri~=nil then 
								si:load(ri);
							end;
						elseif li then 
							if not(si.prof)then 
								local ri=YQ[li];
								si:load(if ri==nil then si.def else ri);
							end;
							local ri=si.bnd;
							if ri then 
								local Gi,ai,mi=vQ[li];
								if type(Gi)=="table"then 
									ai,mi=type(Gi.k)=="string"and Gi.k or nil,(Gi.m=="hold"or Gi.m=="toggle")and Gi.m or nil;
									if si.kind=="sld"then 
										if type(Gi.v)=="number"then 
											ri.v=si:rnd(Gi.v);
										end;
									end;
								else 
									if si.kind=="sld"then 
										ri.v=si.val;
									end;
								end;
								if ri.key~=ai then 
									si:setbind(ai,mi);
								elseif mi then 
									if ri.mode~=mi then 
										si:setbind(ai,mi);
									end;
								end;
							end;
							ri=si.ind;
							if ri then 
								local vQ=DQ[li];
								if type(vQ)=="table"then 
									ri.on=vQ.on==true;
									ri.name=type(vQ.n)=="string"and vQ.n or"";
								else 
									ri.on=si.o.ind~=nil and si.o.ind~=false;
									ri.name=type(si.o.ind)=="string"and si.o.ind or"";
								end;
							end;
						end;
					end;
					YQ=iQ.profs;
					for vQ=1,#YQ,1 do 
						fi=YQ[vQ];
						DQ=Ni[fi.id];
						if type(DQ)=="table"then 
							fi:load(DQ);
						else 
							fi.data={};
							fi:apply();
						end;
					end;
					Q(jQ.ui);
					pQ();
					return true;
				end;
				local function Q(jQ,YQ)
					local vQ=aQ({meta={name=jQ,modified=L(),ver=iQ.ver},data=YQ});
					return vQ~=nil and cQ.write(_Q(jQ),vQ);
				end;
				local function jQ(YQ)
					kQ.cfg=YQ;
					cQ.write(iQ.dir.."/last.txt",YQ or"");
				end;
				local function YQ(vQ)
					if type(vQ)~="string"then 
						return nil;
					elseif vQ==""then 
						return nil;
					end;
					local DQ=mQ(vQ);
					if DQ then 
					else 
						local Ni,fi=pcall(rQ,vQ);
						DQ=if Ni then(mQ(fi))else DQ;
					end;
					if DQ then 
						if type(DQ.data)=="table"then 
							return DQ.data;
						end;
					end;
					return DQ;
				end;
				local rQ={seen={},busy={},get=false,pack=function(vQ)
					local DQ=YQ(vQ);
					if type(DQ)~="table"then 
						return nil;
					elseif type(DQ.flags)~="table"then 
						return nil;
					end;
					vQ={};
					for Ni,fi in next,DQ.flags,nil do 
						local li=iQ.fl[Ni];
						if li then 
							if not(li.o.nocfg)then 
								vQ[Ni]=fi;
							end;
						else 
							vQ[Ni]=fi;
						end;
					end;
					return aQ({data={flags=vQ,binds=DQ.binds,inds=DQ.inds,profs=DQ.profs}});
				end,fail=function(vQ,DQ)
					if vQ==404 then 
						return"Share code {"..tostring(DQ).."} not found";
					elseif vQ==429 then 
						return"Too many share requests, wait a minute";
					elseif vQ==413 then 
						return"Config is too big to share";
					elseif vQ==400 then 
						return"Config can not be shared";
					end;
					return"Share server is not responding";
				end,names=function()
					local vQ,DQ={},cQ.list(y());
					for Ni=1,#DQ,1 do 
						local fi=S(DQ[Ni],"([^/\\]+)%.json$");
						if fi then 
							vQ[#vQ+1]=fi;
						end;
					end;
					I(vQ);
					return M(vQ,"\0");
				end};
				iQ.export=function(M)
					return aQ({meta={name=kQ.cfg or"shared",modified=L(),ver=iQ.ver},data=uQ()});
				end;
				iQ.share=function(L)
					local M=L:export();
					return M and qQ(M)or nil;
				end;
				iQ.import=function(L,M)
					L=YQ(M);
					if not L then 
						return false;
					end;
					return xQ(L);
				end;
				iQ.save=function(L,M)
					M=NQ(M or kQ.cfg or"default");
					M=if M==""then"default"else M;
					if Q(M,uQ())then 
						jQ(M);
						L:notify("Saved config {"..M.."}","ok");
						m();
						return true;
					end;
					return false;
				end;
				iQ.load=function(L,M)
					M=NQ(M);
					local vQ=YQ(cQ.read(_Q(M)));
					if not(vQ)then 
						L:notify("Config {"..M.."} is broken","bad");
						return false;
					end;
					xQ(vQ);
					jQ(M);
					L:notify("Loaded config {"..M.."}","ok");
					m();
					return true;
				end;
				iQ.create=function(L,M,vQ)
					M=NQ(M);
					if M==""then 
						L:notify("Enter a config name","warn");
						return false;
					end;
					if cQ.has(_Q(M))then 
						L:notify("Config {"..M.."} already exists","warn");
						return false;
					end;
					vQ=S(tostring(vQ or""),"^%s*(.-)%s*$")or"";
					if vQ~=""then 
						if rQ.get then 
							return false;
						end;
						local DQ,Ni=kQ.share;
						if DQ then 
							if#vQ<=32 then 
								rQ.get=true;
								local fi,li,si=pcall(DQ.get,vQ);
								rQ.get=false;
								if kQ.dead then 
									return false;
								end;
								local DQ=fi and YQ(li)or nil;
								if not(DQ)then 
									L:notify(rQ.fail(fi and si,vQ),"bad");
									return false;
								end;
								Ni=DQ;
							else 
								Ni=(YQ(vQ));
							end;
						else 
							Ni=(YQ(vQ));
						end;
						if not(Ni)then 
							L:notify("Share code is invalid","bad");
							return false;
						end;
						if cQ.has(_Q(M))then 
							L:notify("Config {"..M.."} already exists","warn");
							return false;
						end;
						xQ(Ni);
					end;
					Q(M,uQ());
					jQ(M);
					L:notify("Created config {"..M.."}","ok");
					m();
					return true;
				end;
				iQ.sharecode=function(L,Q)
					Q=NQ(Q);
					local M=cQ.read(_Q(Q));
					if not(M)then 
						return nil;
					end;
					local uQ=kQ.share;
					if not(uQ)then 
						setclipboard(qQ(M));
						L:notify("Share code for {"..Q.."} copied");
						return true;
					end;
					local qQ=rQ.seen[Q];
					if qQ then 
						if qQ.raw==M then 
							setclipboard(qQ.code);
							L:notify("Share code {"..qQ.code.."} for {"..Q.."} copied","ok");
							return qQ.code;
						end;
					end;
					if rQ.busy[Q]then 
						return nil;
					end;
					qQ=rQ.pack(M);
					if not qQ then 
						L:notify("Config {"..Q.."} is broken","bad");
						return nil;
					end;
					rQ.busy[Q]=true;
					local xQ,YQ,vQ=pcall(uQ.put,qQ);
					rQ.busy[Q]=nil;
					if kQ.dead then 
						return nil;
					end;
					if(if xQ then type(YQ)~="string"else not xQ)or YQ==""then 
						L:notify(rQ.fail(xQ and vQ),"bad");
						return nil;
					end;
					rQ.seen[Q]={raw=M,code=YQ};
					setclipboard(YQ);
					L:notify("Share code {"..YQ.."} for {"..Q.."} copied","ok");
					return YQ;
				end;
				iQ.delete=function(L,Q)
					Q=NQ(Q);
					cQ.del(_Q(Q));
					if kQ.cfg==Q then 
						jQ(nil);
					end;
					L:notify("Deleted config {"..Q.."}");
					m();
				end;
				iQ.rename=function(L,Q,M)
					Q,M=NQ(Q),NQ(M);
					if M==""then 
						return false;
					elseif Q==M then 
						return false;
					elseif cQ.has(_Q(M))then 
						return false;
					end;
					local uQ=mQ(cQ.read(_Q(Q)));
					if not(uQ)then 
						return false;
					end;
					if type(uQ.meta)=="table"then 
						uQ.meta.name=M;
					end;
					local qQ=aQ(uQ);
					if qQ then 
						if not(cQ.write(_Q(M),qQ))then 
							return false;
						end;
					else 
						return false;
					end;
					cQ.del(_Q(Q));
					if kQ.cfg==Q then 
						jQ(M);
					end;
					L:notify("Renamed {"..Q.."} to {"..M.."}");
					m();
					return true;
				end;
				iQ.list=function(L)
					local Q,M={},cQ.list(y());
					for uQ=1,#M,1 do 
						L=M[uQ];
						uQ=S(L,"([^/\\]+)%.json$");
						if uQ then 
							local S=mQ(cQ.read(L));
							local L,M,qQ=S and S.meta,#Q+1,{name=uQ};
							qQ.modified,Q[M]=type(L)=="table"and tostring(L.modified or"")or"",qQ;
						end;
					end;
					I(Q,function(L,S)
						return X(L.name)<X(S.name);
					end);
					return Q;
				end;
				iQ.current=function(L)
					return kQ.cfg;
				end;
				iQ.get=function(L,X)
					return L.flags[X];
				end;
				iQ.set=function(L,X,Q,S)
					local M=L.fl[X];
					if not(M)then 
						return nil;
					end;
					if M.kind=="cpk"then 
						M:set(Q,S);
					else 
						M:set(Q);
					end;
					return M;
				end;
				iQ.el=function(L,X)
					return L.fl[X];
				end;
				iQ.onunload=function(L,L)
					kQ.unl[#kQ.unl+1]=L;
				end;
				local function L(X,Q,S,M,I)
					local uQ=QQ("ImageButton",{Size=l(22,22),BackgroundColor3=sQ,BackgroundTransparency=1,LayoutOrder=S,ZIndex=3,Parent=X});
					SQ(uQ,5);
					local X=QQ("ImageLabel",{AnchorPoint=s(0.5,0.5),Position=g(0.5,0.5),Size=l(13,13),Image=XQ(Q),ZIndex=3,Parent=uQ},{ImageColor3=I or"dim"});
					Ri(uQ,M,function()
						w(uQ,{BackgroundTransparency=ZQ.ctl},0.1);
						w(X,{ImageColor3=tQ.txt},0.1);
					end,function()
						w(uQ,{BackgroundTransparency=1},0.1);
						w(X,{ImageColor3=tQ[I or"dim"]},0.1);
					end);
					return uQ,X;
				end;
				local function X(Q,S)
					local M=S.name;
					local I=kQ.cfg==M;
					local uQ=Q:add(30);
					local Q=QQ("TextLabel",{Position=l(12,0),Size=f(1,-230,1,0),Text=M,FontFace=I and LQ.b or LQ.s,TextSize=13,TextTruncate=UQ,ZIndex=2,Parent=uQ},{TextColor3=I and"acc"or"txt"});
					QQ("TextLabel",{AnchorPoint=s(1,0),Position=f(1,-108,0,0),Size=l(110,30),Text=S.modified~=""and S.modified or"never saved",TextSize=11,TextXAlignment=b.Right,ZIndex=2,Parent=uQ},{TextColor3="dim"});
					S=QQ("Frame",{AnchorPoint=s(1,0.5),Position=f(1,-6,0.5,0),Size=l(0,22),AutomaticSize=p,ZIndex=3,Parent=uQ});
					IQ(S,2,H.Right);
					local b,qQ,xQ,jQ,YQ=L(S,I and"save"or"load",1),L(S,"copy",2),L(S,"pencil",3),L(S,"trash",4);
					GQ(b.MouseButton1Click,function()
						if I then 
							iQ:save(M);
						else 
							iQ:load(M);
						end;
					end);
					GQ(qQ.MouseButton1Click,function()
						k(iQ.sharecode,iQ,M);
					end);
					local L=false;
					GQ(jQ.MouseButton1Click,function()
						if L then 
							iQ:delete(M);
							return;
						end;
						L=true;
						w(YQ,{ImageColor3=tQ.bad},0.12);
						iQ:notify("Click again to delete {"..M.."}","warn",2.5);
						B(2.5,function()
							if YQ.Parent then 
								L=false;
								w(YQ,{ImageColor3=tQ.dim},0.12);
							end;
						end);
					end);
					GQ(xQ.MouseButton1Click,function()
						Q.Visible=false;
						local L=QQ("TextBox",{Position=l(8,4),Size=f(1,-226,0,22),BackgroundColor3=sQ,BackgroundTransparency=ZQ.ctl,Text=M,TextSize=13,ZIndex=4,Parent=uQ});
						SQ(L,5);
						JQ(L,0.5,tQ.acc);
						eQ(L,4,4,0,0);
						GQ(L.FocusLost,function(S)
							local I=NQ(L.Text);
							L:Destroy();
							Q.Visible=true;
							if S then 
								if I~=""then 
									if I~=M then 
										iQ:rename(M,I);
									end;
								end;
							end;
						end);
						L:CaptureFocus();
					end);
					return uQ;
				end;
				local function L()
					if not(kQ.dead)then 
						if rQ.names()~=rQ.sig then 
							m();
						end;
					end;
				end;
				m=function()
					if kQ.dead then 
						return;
					end;
					rQ.sig=rQ.names();
					local Q,S=iQ:list(),kQ.cfgl;
					if S then 
						S(Q);
					end;
					S=kQ.cdd;
					if S then 
						local M=table.create(#Q);
						for I=1,#Q,1 do 
							M[I]=Q[I].name;
						end;
						S.values=M;
						S.val=kQ.cfg and J(M,kQ.cfg)and kQ.cfg or nil;
						S:draw();
					end;
				end;
				N.configs=function(Q,S)
					S=S or{};
					local M=Q:section({name="Configs"}):blk();
					function kQ.cfgl(I)
						M:clear();
						if#I==0 then 
							local k=M:add(30,true);
							QQ("TextLabel",{Position=l(12,0),Size=f(1,-24,1,0),Text="No configs yet. Create one on the right.",TextSize=13,TextTruncate=UQ,Parent=k},{TextColor3="dim"});
							return;
						end;
						for k=1,#I,1 do 
							X(M,I[k]);
						end;
					end;
					local X=Q:section({name="Create",side=2});
					X.tmp=true;
					local M=X:input({placeholder="Config name",nosearch=true});
					local I=X:input({placeholder="Share code (optional)",nosearch=true});
					X:button({name="Create config",icon="plus",style="primary",cb=function()
						local X,k=M.val,I.val;
						if iQ:create(X,k)then 
							M:set("",true);
							I:set("",true);
						end;
					end});
					m();
					if S.autoload~=false then 
						d(function()
							local X=cQ.read(iQ.dir.."/last.txt");
							if X then 
								if X~=""then 
									if cQ.has(_Q(X))then 
										if not(kQ.dead)then 
											iQ:load(X);
										end;
									end;
								end;
							end;
						end);
					end;
					return Q;
				end;
				u.configs=function(X,Q)
					X:page("Configs"):configs(Q);
					return X;
				end;
				local X,Q={"BackgroundColor3","TextColor3","ImageColor3","Color","PlaceholderColor3","ScrollBarImageColor3"},{};
				for S=1,#X,1 do 
					Q[S]="t_"..X[S];
				end;
				local function S()
					local M=iQ.els;
					for I=1,#M,1 do 
						M[I]:draw();
					end;
					M=kQ.win;
					if M then 
						for I=1,#M.tabs,1 do 
							M.tabs[I]:navdraw();
						end;
					end;
					pQ();
					m();
				end;
				iQ.settheme=function(M,I,k)
					if tQ[I]==nil then 
						return;
					elseif typeof(k)~="Color3"then 
						return;
					end;
					tQ[I]=k;
					M=kQ.gui;
					if M then 
						local b=M:GetDescendants();
						for M=1,#b,1 do 
							local UQ=b[M];
							for M=1,#Q,1 do 
								if UQ:GetAttribute(Q[M])==I then 
									UQ[X[M]]=k;
								end;
							end;
						end;
					end;
					S();
				end;
				D=L;end;
			local L={key="polar"};
				L.rk=r:GenerateGUID(false);
				local X;
				do 
				local Q=Enum.MouseBehavior.Default;
				local function S(M)
					local I,k=pcall(getloadedmodules);
					return I and type(k)=="table"and J(k,M)~=nil;
				end;
				local function M()
					local I=L.t;
					if I==nil then 
						I=false;
						local k=G:FindFirstChild("Controllers");
						local G=k and(k:FindFirstChild("CameraController"));
						if G then 
							if G:IsA("ModuleScript")then 
								if S(G)then 
									local S,b=pcall(require,G);
									k=S and type(b)=="table"and b.isForceLockOverrideActive;
									if type(k)=="function"then 
										S,b=pcall(debug.getupvalues,k);
										if S then 
											if type(b)=="table"then 
												local G=I;
												for S,S in next,b,nil do 
													if type(S)=="table"then 
														G=S;
														break;
													end;
												end;
												I=G;
											else 
											end;
										else 
										end;
									else 
									end;
								else 
								end;
							else 
							end;
						else 
						end;
						L.t=I;
					else 
					end;
					return I or nil;
				end;
				local function G(S)
					S=S==true;
					if L.on==S then 
						return;
					end;
					L.on=S;
					if kQ.modal then 
						kQ.modal.Visible=S;
					end;
					local I=M();
					if S then 
						if I then 
							I[L.key]=true;
						else 
							L.mb,L.mi=z.MouseBehavior,z.MouseIconEnabled;
						end;
						local S,M=L.rk,Enum;
						local k,b=M.RenderPriority.Last,function()
							if I then 
								if I[L.key]==nil then 
									I[L.key]=true;
								end;
							end;
							if z.MouseBehavior~=Q then 
								z.MouseBehavior=Q;
							end;
							if not(z.MouseIconEnabled)then 
								z.MouseIconEnabled=true;
							end;
						end;
						C:BindToRenderStep(S,k.Value,b);
						return;
					end;
					pcall(C.UnbindFromRenderStep,C,L.rk);
					if I then 
						I[L.key]=nil;
					elseif L.mb then 
						z.MouseBehavior=L.mb;
						z.MouseIconEnabled=L.mi;
					end;
					L.mb=nil;
					L.mi=nil;
				end;
				X=G;end;
			local G,Q,S;
				do 
				local M={off={},rg={},dead={}};
				local function I(k,b)
					local UQ=M.d;
					if k then 
						if UQ then 
						else 
							UQ=Instance.new("DepthOfFieldEffect");
							UQ.Name=r:GenerateGUID(false);
							UQ.FarIntensity=0;
							UQ.FocusDistance=0;
							UQ.InFocusRadius=0.1;
							UQ.NearIntensity=1;
							UQ.Enabled=false;
							M.d=UQ;
						end;
						if M.ni~=b then 
							M.ni=b;
							UQ.NearIntensity=b;
						end;
						if M.on then 
							return;
						end;
						M.on=true;
						local k=a:GetChildren();
						for b=1,#k,1 do 
							local _Q=k[b];
							if _Q:IsA("DepthOfFieldEffect")then 
								if _Q~=UQ then 
									if _Q.Enabled then 
										M.off[_Q]=true;
										_Q.Enabled=false;
									end;
								end;
							end;
						end;
						UQ.Parent=a;
						UQ.Enabled=true;
					elseif M.on then 
						M.on=false;
						if UQ then 
							UQ.Enabled=false;
						end;
						for a in next,M.off,nil do 
							if a.Parent then 
								a.Enabled=true;
							end;
						end;
						e(M.off);
					end;
				end;
				local function a(k,b,UQ,_Q,NQ)
					if M.rg[k]then 
						return;
					end;
					local uQ=Instance.new("Part");
					uQ.Name=r:GenerateGUID(false);
					uQ.Material=Enum.Material.Glass;
					uQ.Color=CQ;
					uQ.Transparency=1;
					uQ.Anchored=true;
					uQ.CanCollide=false;
					uQ.CanQuery=false;
					uQ.CanTouch=false;
					uQ.CastShadow=false;
					uQ.Size=Vector3.new(1,1,0.001);
					local CQ=Instance.new("SpecialMesh");
					CQ.MeshType=Enum.MeshType.Brick;
					CQ.Scale=Vector3.new(0,0,0);
					CQ.Parent=uQ;
					M.rg[k]={p=uQ,m=CQ,f=b,ix=UQ or 3,iy=_Q or UQ or 3,v=false,lead=NQ==true};
				end;
				local function k(b)
					local UQ=M.rg[b];
					if UQ then 
						M.rg[b]=nil;
						UQ.p:Destroy();
					end;
				end;
				local function b(UQ,_Q,NQ)
					local uQ=UQ:ScreenPointToRay(_Q,NQ);
					return uQ.Origin+uQ.Direction*0.001;
				end;
				local function UQ(_Q)
					local NQ=workspace.CurrentCamera;
					if NQ then 
						if kQ.dead then 
							return;
						end;
					else 
						return;
					end;
					local uQ,CQ,qQ=kQ.blur and kQ.live,M.dead;
					local rQ,xQ=false;
					for jQ,YQ in next,M.rg,nil do 
						local vQ=0;
						if jQ.Parent then 
							if uQ then 
								if jQ.Visible then 
									local DQ,Ni=pcall(YQ.f);
									vQ=DQ and tonumber(Ni)or 0;
								else 
								end;
							else 
							end;
						else 
							CQ[#CQ+1]=jQ;
						end;
						qQ=if YQ.lead then T(qQ or 0,vQ)else qQ;
						local DQ=false;
						if vQ>(YQ.lead and 0.01 or 0.45)then 
							local vQ,Ni=jQ.AbsolutePosition,jQ.AbsoluteSize;
							local jQ,fi,li,si=vQ.X+YQ.ix,vQ.Y+YQ.iy,vQ.X+Ni.X-YQ.ix,vQ.Y+Ni.Y-YQ.iy;
							if li-jQ>2 then 
								if si-fi>2 then 
									local vQ,Ni,ri,Gi,ai,mi,ci=true,true,xQ or NQ.CFrame,b(NQ,jQ,fi),b(NQ,li,fi),b(NQ,li,si),YQ.p;
									ci.CFrame=CFrame.fromMatrix((Gi+mi)/2,ri.XVector,ri.YVector,ri.ZVector);
									YQ.m.Scale=Vector3.new((ai-Gi).Magnitude,(ai-mi).Magnitude,0);
									if ci.Parent~=NQ then 
										ci.Parent=NQ;
									end;
									DQ,rQ,xQ=vQ,Ni,ri;
								else 
								end;
							else 
							end;
						else 
						end;
						if YQ.v~=DQ then 
							YQ.v=DQ;
							YQ.p.Transparency=DQ and 0.98 or 1;
						end;
					end;
					for b=#CQ,1,-1 do 
						k(CQ[b]);
						CQ[b]=nil;
					end;
					NQ,uQ=qQ and qQ>0 and qQ<0.999 and qQ or 1,M.c or 0;
					uQ=if rQ then if NQ<uQ then NQ else Y(NQ,uQ+(tonumber(_Q)or 0.016666666666666666)*4)else 0;
					M.c=uQ;
					I(rQ,P(uQ^2.5*500+0.5)/500);
				end;
				local function k()
					for b,b in next,M.rg,nil do 
						b.p:Destroy();
					end;
					e(M.rg);
					I(false);
					if M.d then 
						M.d:Destroy();
						M.d=nil;
					end;
					M.ni=nil;
					M.c=nil;
				end;
				G,Q,S=a,UQ,k;end;
			local a=TweenInfo.new(0.2,gQ,Enum.EasingDirection.Out);
				local M=TweenInfo.new(0.18,Enum.EasingStyle.Sine,Enum.EasingDirection.Out);
				local function I(k)
					local b=kQ.hold;
					local UQ=kQ.cv;
					kQ.fn=kQ.fn+1;
					local _Q=kQ.fn;
					if kQ.ft then 
						kQ.ft:Cancel();
						kQ.ft=nil;
					end;
					if b.Parent~=UQ then 
						UQ.GroupTransparency=k and 1 or 0;
						b.Parent=UQ;
					end;
					b.Visible=true;
					UQ.Visible=true;
					UQ.Interactable=k;
					local NQ=q:Create(UQ,k and a or M,{GroupTransparency=k and 0 or 1});
					kQ.ft=NQ;
					local function q(a)
						if kQ.dead then 
							return;
						elseif kQ.fn~=_Q then 
							return;
						elseif a~=fQ then 
							return;
						end;
						kQ.ft=nil;
						b.Visible=k;
						b.Parent=kQ.gui;
						UQ.Visible=false;
					end;
					NQ.Completed:Once(q);
					NQ:Play();
				end;
				local function q()
					local a,M=kQ.us,kQ.gui;
					if a then 
						if not(M)then 
							return;
						end;
					else 
						return;
					end;
					local k,b=iQ.flags;
					if k.ps_fscale and type(k.ps_scale)=="number"then 
						b=k.ps_scale;
					else 
						local k=M.AbsoluteSize;
						k=if k.Y<=0 then workspace.CurrentCamera.ViewportSize else k;
						local M=kQ.hold.Size;
						b=E(Y((k.Y-40)/M.Y.Offset,(k.X-40)/M.X.Offset),0.45,1);
					end;
					if kQ.sc==b then 
						if kQ.skd then 
							return;
						end;
					end;
					kQ.sc=b;
					kQ.skd=true;
					a.Scale=b;
					yQ(b,kQ.hold);
					d(function()
						local a=kQ.pops;
						for M=1,#a,1 do 
							a[M]:clampit();
						end;
					end);
				end;
				iQ.toggle=function(a,M)
					if kQ.dead then 
						return;
					elseif not(kQ.root)then 
						return;
					end;
					M=if M==nil then not kQ.open else M;
					if M==kQ.open then 
						return;
					end;
					kQ.open=M;
					t.hh.Visible=M;
					n.hh.Visible=M;
					if c.hh then 
						c.hh.Visible=M;
					end;
					if not(M)then 
						_(true);
						wQ();
						a=kQ.listen;
						if a then 
							kQ.listen=nil;
							a.lst=false;
							a:draw();
						end;
						local a=z:GetFocusedTextBox();
						if a then 
							local k=kQ.gui;
							if a:IsDescendantOf(k)then 
								a:ReleaseFocus();
							end;
						end;
					end;
					X(M);
					I(M);
					Ki();
					pQ();
					if M then 
						D();
					end;
					R();
					if M then 
						d(function()
							local a=kQ.win;
							if a then 
								if kQ.open then 
									a:barhl(false);
								end;
							end;
						end);
					end;
				end;
				local function a()
					kQ.prefs=mQ(cQ.read(iQ.dir.."/prefs.json"))or{};
				end;
				WQ=function()
					if kQ.pst then 
						return;
					end;
					kQ.pst=true;
					B(0.5,function()
						kQ.pst=false;
						if kQ.dead then 
							return;
						end;
						local M=iQ.flags;
						local function I(k)
							if not(k)then 
								return nil;
							end;
							local B=gi(k);
							return{B.X.Scale,B.X.Offset,B.Y.Scale,B.Y.Offset};
						end;
						cQ.write(iQ.dir.."/prefs.json",aQ({key=M.ps_key,acc=typeof(M.ps_acc)=="Color3"and PQ(M.ps_acc)or nil,blur=M.ps_blur,op=M.ps_op,fscale=M.ps_fscale,scale=M.ps_scale,wm=M.ps_wm,wms=M.ps_wms,kb=M.ps_kb,spec=M.ps_spec,logs=M.ps_logs,size=kQ.hold and{kQ.hold.Size.X.Offset,kQ.hold.Size.Y.Offset},mob=I(kQ.mob),kbp=I(t.g),wmp=I(n.g),spp=I(c.g)})or"{}");
					end);
				end;
				local function M(I)
					if type(I)=="table"then 
						if#I==4 then 
							return f(tonumber(I[1])or 0,tonumber(I[2])or 0,tonumber(I[3])or 0,tonumber(I[4])or 0);
						end;
					end;
					return nil;
				end;
				local function I()
					local k=kQ.root;
					if k then 
						k.BackgroundTransparency=kQ.bgt;
					end;
					for k,B in next,kQ.hbg,nil do 
						if k.Parent then 
							k.BackgroundTransparency=Y(kQ.bgt+(tonumber(B)or 0),0.9);
						else 
							kQ.hbg[k]=nil;
						end;
					end;
				end;
				N.settings=function(N)
					local Y=kQ.prefs or{};
					xi(kQ.mk,kQ.mkey);
					local k=N:section({name="Menu"});
					k:keybind({name="Menu key",flag="ps_key",nocfg=true,nonone=true,nomouse=true,default=kQ.mkey,onpress=function()
						iQ:toggle();
					end,cb=function(B)
						kQ.mkey=B;
						WQ();
					end});
					k:colorpicker({name="Accent color",flag="ps_acc",nocfg=true,default=tQ.acc,cb=function(B)
						iQ:settheme("acc",B);
						WQ();
					end});
					k:toggle({name="Background blur",flag="ps_blur",nocfg=true,default=kQ.blur,cb=function(B)
						kQ.blur=B;
						WQ();
					end});
					k:slider({name="Background opacity",flag="ps_op",nocfg=true,min=50,max=100,suffix="%",default=P((1-kQ.bgt)*100+0.5),cb=function(B)
						kQ.bgt=1-B/100;
						I();
						WQ();
					end});
					local I=k:toggle({name="Custom scale",flag="ps_fscale",nocfg=true,default=Y.fscale==true,cb=function()
						q();
						WQ();
					end});
					I:slider({flag="ps_scale",nocfg=true,release=true,min=0.5,max=1.5,dec=2,suffix="x",sw=64,default=tonumber(Y.scale)or 1,cb=function()
						q();
						WQ();
					end}):dep(I);
					I=N:section({name="Overlay",side=2});
					I:toggle({name="Watermark",flag="ps_wm",nocfg=true,default=n.on,cb=function(Y)
						n.on=Y;
						zi(n.g,Y);
						WQ();
					end}):dropdown({flag="ps_wms",nocfg=true,multi=true,values=F,default=n.show,w=112,cb=function(Y)
						n.show=Y;
						j();
						WQ();
					end});
					I:toggle({name="Keybind list",flag="ps_kb",nocfg=true,default=t.on,cb=function(j)
						t.on=j;
						pQ();
						WQ();
					end});
					if c.use then 
						I:toggle({name="Spectator list",flag="ps_spec",nocfg=true,default=c.on,cb=function(j)
							c.on=j;
							R();
							WQ();
						end});
					end;
					I:toggle({name="Event logs",flag="ps_logs",nocfg=true,default=Z.on,cb=function(R)
						Z.on=R;
						WQ();
					end});
					I:button({name="Reset overlay",icon="refresh",cb=function()
						ui(t.g,kQ.kbd);
						ui(n.g,kQ.wmd);
						if c.g then 
							ui(c.g,kQ.spd);
						end;
						WQ();
					end});
					I:button({name="Unload",icon="power",style="danger",cb=function()
						iQ:unload();
					end});
					q();
					return N;
				end;
				u.settings=function(R)
					R:page("Settings"):settings();
					return R;
				end;
				local function R(N,u,j,Y)
					GQ(N.InputBegan,function(N)
						local I=N.UserInputType;
						if bQ(I)then 
							if j then 
								if not(j())then 
									return;
								end;
							end;
						else 
							return;
						end;
						local j=I==hQ and dQ(N)or BQ();
						local I=gi(u);
						HQ(function(k)
							local B=k-j;
							ui(u,f(I.X.Scale,I.X.Offset+P(B.X+0.5),I.Y.Scale,I.Y.Offset+P(B.Y+0.5)));
						end,Y,nil,N);
					end);
				end;
				local function N(u,j)
					GQ(u.InputBegan,function(u)
						local Y=u.UserInputType;
						if not(bQ(Y))then 
							return;
						end;
						local I=Y==hQ and dQ(u)or BQ();
						local Y=j.Size;
						HQ(function(k)
							local B,d=(k-I)/nQ(),workspace.CurrentCamera.ViewportSize/nQ();
							j.Size=l(E(Y.X.Offset+B.X,680,T(680,d.X-40)),E(Y.Y.Offset+B.Y,400,T(400,d.Y-40)));
						end,function()
							WQ();
						end,nil,u);
					end);
				end;
				local function u(j,Y)
					local I,k=OQ(iQ.dir.."/assets/astolfo.png",j.mobimg or"https://cdn3.emoji.gg/emojis/3859-astolfowink.png",1000),z.TouchEnabled and 46 or 52;
					local B,d=kQ.gui.AbsoluteSize,j.mobile;
					if d==nil then 
						local j,b=pcall(z.GetPlatform,z);
						d=if j and typeof(b)=="EnumItem"and b~=Enum.Platform.None then b==Enum.Platform.IOS or b==Enum.Platform.Android else z.TouchEnabled and not z.MouseEnabled;
					else 
					end;
					local j=QQ("ImageButton",{Size=l(k,k),Position=M(Y.mob)or l(16,P(T(B.Y,400)*0.3)),Image=I or XQ("code"),ImageTransparency=1,ZIndex=30,Visible=false,Parent=kQ.gui});
					local Y,I=QQ("UIScale",{Parent=j}),0;
					function kQ.mobv(B)
						I+=1;
						local b=I;
						if B then 
							j.Visible=true;
							w(j,{ImageTransparency=0},0.2,gQ);
						elseif j.Visible then 
							w(j,{ImageTransparency=1},0.2,gQ).Completed:Once(function(B)
								if B==fQ then 
									if I==b then 
										j.Visible=false;
									end;
								end;
							end);
						end;
					end;
					GQ(j.InputBegan,function(I)
						local B=I.UserInputType;
						if not(bQ(B))then 
							return;
						end;
						local b=B==hQ and dQ(I)or BQ();
						local B,UQ=j.Position,false;
						w(Y,{Scale=0.9},0.08,gQ);
						HQ(function(_Q)
							local NQ=_Q-b;
							if not(UQ)then 
								if NQ.Magnitude<6 then 
									return;
								end;
							end;
							UQ=true;
							_Q=kQ.gui.AbsoluteSize;
							j.Position=l(E(B.X.Offset+NQ.X,0,T(0,_Q.X-k)),E(B.Y.Offset+NQ.Y,0,T(0,_Q.Y-k)));
						end,function(k)
							w(Y,{Scale=1},0.16);
							if UQ then 
								WQ();
							elseif k then 
								iQ:toggle();
							end;
						end,nil,I);
					end);
					if d then 
						kQ.mobv(true);
					end;
					return j;
				end;
				iQ.window=function(j,Y)
					Y=Y or{};
					j=zQ.polar_lib;
					if j then 
						if j~=iQ then 
							if type(j.unload)=="function"then 
								pcall(j.unload,j);
							end;
						end;
					end;
					zQ.polar_lib=iQ;
					iQ.dir=Y.folder or iQ.dir;
					kQ.brand=Y.title or"polar";
					kQ.share=type(Y.share)=="table"and type(Y.share.put)=="function"and type(Y.share.get)=="function"and Y.share or nil;
					cQ.dir(iQ.dir);
					cQ.dir(y());
					cQ.dir(iQ.dir.."/fonts");
					cQ.dir(iQ.dir.."/assets");
					if Y.font~=false then 
						oQ(iQ.dir.."/fonts",Y.font);
					end;
					EQ(iQ.dir.."/assets");
					a();
					j=kQ.prefs;
					local a=TQ(j.acc);
					if a then 
						tQ.acc=a;
					end;
					kQ.blur=j.blur~=false;
					if tonumber(j.op)then 
						kQ.bgt=E(1-tonumber(j.op)/100,0,0.5);
					end;
					n.on=j.wm~=false;
					if type(j.wms)=="table"then 
						a={};
						for E=1,#j.wms,1 do 
							local y=j.wms[E]=="Name"and"User"or j.wms[E];
							if J(F,y)then 
								if not(J(a,y))then 
									a[#a+1]=y;
								end;
							end;
						end;
						n.show=a;
					end;
					n.title=Y.script or kQ.brand;
					t.on=j.kb~=false;
					c.on=j.spec~=false;
					c.use=Y.spectators==true;
					Z.on=j.logs~=false;
					a=Y.key;
					a=if typeof(a)=="EnumItem"then a.Name else a;
					kQ.mkey=type(j.key)=="string"and j.key or a or"Insert";
					a=QQ("ScreenGui",{Name=r:GenerateGUID(false),IgnoreGuiInset=true,ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=10000,AutoLocalize=false});
					kQ.gui=a;
					qi(a);
					kQ.probe=QQ("Frame",{Size=l(0,0),Parent=a});
					kQ.cv=QQ("CanvasGroup",{Size=g(1,1),GroupTransparency=1,Visible=false,ZIndex=5,Parent=a});
					local F=type(j.size)=="table"and j.size or Y.size or{780,470};
					local r=QQ("Frame",{Size=l(T(680,P(tonumber(F[1])or 780)),T(400,P(tonumber(F[2])or 470))),Visible=false,ZIndex=5,Parent=a});
					kQ.hold=r;
					kQ.sc=1;
					kQ.us=QQ("UIScale",{Parent=r});
					hi(r,10,0);
					F=QQ("Frame",{Size=g(1,1),BackgroundTransparency=kQ.bgt,ZIndex=1,Parent=r},{BackgroundColor3="bg"});
					kQ.root=F;
					SQ(F,10);
					JQ(F,ZQ.edge);
					FQ(F);
					G(F,function()
						if not(r.Visible)then 
							return 0;
						end;
						local G=kQ.cv;
						if r.Parent==G then 
							return G.Visible and 1-G.GroupTransparency or 0;
						end;
						return 1;
					end,3,3,true);
					local G=QQ("Frame",{Size=f(1,0,0,40),Parent=F});
					local E=QQ("Frame",{Size=g(1,1),ClipsDescendants=true,ZIndex=0,Parent=G});
					SQ(QQ("Frame",{Size=f(1,0,1,12),BackgroundColor3=sQ,BackgroundTransparency=0.976,ZIndex=0,Parent=E}),10);
					E=QQ("TextButton",{Size=g(1,1),ZIndex=0,Parent=G});
					QQ("Frame",{Position=l(0,40),Size=f(1,0,0,1),BackgroundColor3=sQ,BackgroundTransparency=ZQ.line,Parent=F});
					local T=QQ("Frame",{Position=l(14,0),Size=l(0,40),AutomaticSize=p,ZIndex=2,Parent=G});
					IQ(T,8);
					if Y.logo then 
						local J=Y.logo;
						J=if type(J)=="string"then if A(J,"^https?://")then OQ(iQ.dir.."/assets/logo.png",J,100)else J else J;
						QQ("ImageLabel",{Size=l(Y.logow or 24,24),Image=XQ(J),LayoutOrder=1,Parent=T});
					else 
						QQ("TextLabel",{Size=l(0,40),AutomaticSize=p,Text=kQ.brand,FontFace=LQ.b,TextSize=15,LayoutOrder=1,Parent=T});
					end;
					QQ("Frame",{Size=l(4,1),LayoutOrder=2,Parent=T});
					local A=QQ("ImageButton",{Size=l(24,24),BackgroundColor3=sQ,BackgroundTransparency=ZQ.ctl,LayoutOrder=3,Parent=T});
					SQ(A,6);
					JQ(A,ZQ.ctle);
					local J=QQ("ImageLabel",{AnchorPoint=s(0.5,0.5),Position=g(0.5,0.5),Size=l(13,13),Image=XQ("save"),Parent=A},{ImageColor3="dim"});
					Ri(A,nil,function()
						w(A,{BackgroundTransparency=ZQ.ctlh},0.12);
						w(J,{ImageColor3=tQ.txt},0.12);
					end,function()
						w(A,{BackgroundTransparency=ZQ.ctl},0.12);
						w(J,{ImageColor3=tQ.dim},0.12);
					end);
					GQ(A.MouseButton1Click,function()
						iQ:save();
					end);
					local A=VQ(T);
					A.tmp=true;
					kQ.cdd=A:dropdown({par=T,lo=4,auto=true,h=24,none=true,empty="No config",values={},cb=function(J)
						if J then 
							if J~=kQ.cfg then 
								iQ:load(J);
							end;
						end;
					end});
					A=QQ("Frame",{AnchorPoint=s(1,0),Position=f(1,-16,0,0),Size=l(0,40),AutomaticSize=p,ZIndex=2,Parent=G});
					IQ(A,0,H.Right);
					local J,y=QQ("Frame",{Position=l(0,41),Size=f(1,0,1,-89),Parent=F}),QQ("Frame",{AnchorPoint=s(0.5,1),Position=f(0.5,0,1,-9),Size=l(0,32),AutomaticSize=p,BackgroundColor3=sQ,BackgroundTransparency=ZQ.card,ZIndex=3,Parent=F});
					AQ(y);
					JQ(y,ZQ.edge);
					eQ(y,3,3,3,3);
					local I=QQ("Frame",{Size=l(0,26),BackgroundColor3=sQ,BackgroundTransparency=ZQ.tab,ZIndex=3,Parent=y});
					AQ(I);
					local k=QQ("Frame",{Size=l(0,26),AutomaticSize=p,ZIndex=4,Parent=y});
					IQ(k,2);
					kQ.pl=QQ("Frame",{Size=g(1,1),ZIndex=50,Parent=r});
					kQ.modal=QQ("TextButton",{Modal=true,Size=l(0,0),Visible=false,Parent=a});
					local B=QQ("ImageButton",{AnchorPoint=s(1,1),Position=f(1,-6,1,-6),Size=l(11,11),Image=XQ("grip"),ZIndex=10,Parent=F},{ImageColor3="faint"});
					_i(B,nil,"ImageColor3",tQ.faint,tQ.sub);
					N(B,r);
					R(E,r);
					B,E=x:GetGuiInset(),workspace.CurrentCamera.ViewportSize.Y;
					local function N()
						return kQ.open;
					end;
					kQ.kbd=l(16,P(E*0.34));
					kQ.wmd=f(1,-16,0,B.Y+10);
					i(a,M(j.kbp)or kQ.kbd);
					W(a,M(j.wmp)or kQ.wmd);
					R(t.hh,t.g,N,WQ);
					R(n.hh,n.g,N,WQ);
					if c.use then 
						kQ.spd=f(1,-16,0,P(E*0.34));
						KQ(a,M(j.spp)or kQ.spd);
						R(c.hh,c.g,N,WQ);
					end;
					zi(n.g,n.on);
					Z.f=QQ("Frame",{AnchorPoint=s(0.5,0),Position=g(0.5,0.64),Size=l(0,0),AutomaticSize=V,ZIndex=20,Parent=a});
					MQ(Z.f,8,H.Center);
					local R,N,f=0,0,0;
					kQ.md:add(C.Heartbeat:Connect(function(g)
						N+=1;
						R+=g;
						if R>=0.5 then 
							kQ.fps=P(N/R+0.5);
							R,N=0,0;
							O();
							if kQ.open then 
								f+=1;
								if f>=2 then 
									f=0;
									D();
								end;
							end;
						end;
					end));
					kQ.md:add(C.PreRender:Connect(Q));
					kQ.md:add(z.InputBegan:Connect(lQ));
					kQ.md:add(z.InputEnded:Connect(RQ));
					kQ.md:add(z.InputChanged:Connect(o));
					kQ.md:add(z.WindowFocusReleased:Connect(v));
					kQ.md:add(a:GetPropertyChangedSignal("AbsoluteSize"):Connect(q));
					kQ.md:add(r:GetPropertyChangedSignal("Size"):Connect(q));
					kQ.mk={bdown=function()
						iQ:toggle();
					end,bup=function()
					end};
					Fi(kQ.mk,kQ.mkey);
					B=setmetatable({tabs={},top=G,tl=T,tr=A,body=J,root=F,bw=y,bhl=I,bls=k,nn=0},h);
					kQ.win=B;
					if protect_gui then 
						protect_gui(a);
					end;
					a.Parent=gethui();
					kQ.mob=u(Y,j);
					m();
					q();
					T,G=a.AbsoluteSize,r.Size;
					T=if T.X<=0 then workspace.CurrentCamera.ViewportSize else T;
					r.Position=l(P((T.X-G.X.Offset*kQ.sc)/2),P((T.Y-G.Y.Offset*kQ.sc)/2));
					kQ.open=false;
					kQ.live=true;
					iQ:toggle(true);
					return B;
				end;
				iQ.unload=function(R)
					if kQ.dead then 
						return;
					end;
					_(true);
					wQ();
					X(false);
					S();
					kQ.dead=true;
					kQ.live=false;
					kQ.listen=nil;
					kQ.tg=nil;
					if kQ.ft then 
						kQ.ft:Cancel();
						kQ.ft=nil;
					end;
					kQ.md:clean();
					if kQ.gui then 
						kQ.gui:Destroy();
					end;
					local _=kQ.unl;
					for N=1,#_,1 do 
						pcall(_[N]);
					end;
					e(_);
					e(Ui);
					e(ti);
					e(Ci);
					e(t.rows);
					e(kQ.bmap);
					e(kQ.pops);
					e(R.els);
					e(R.fl);
					e(R.flags);
					e(R.profs);
					kQ.gui=nil;
					kQ.root=nil;
					kQ.hold=nil;
					kQ.pl=nil;
					kQ.win=nil;
					kQ.us=nil;
					kQ.mk=nil;
					kQ.probe=nil;
					kQ.cv=nil;
					kQ.mob=nil;
					kQ.mobv=nil;
					kQ.modal=nil;
					kQ.cdd=nil;
					kQ.cfgl=nil;
					kQ.share=nil;
					t.g,t.f,t.hh=nil,nil,nil;
					c.g,c.f,c.hh=nil,nil,nil;
					e(c.rows);
					e(c.list);
					n.g,n.f,n.nl,n.hh,n.p2=nil,nil,nil,nil,nil;
					n.v,n.n={},0;
					Z.f=nil;
					e(Z.l);
					L.t=nil;
					function m()
					end;
					if zQ.polar_lib==R then 
						zQ.polar_lib=nil;
					end;
				end;
				return iQ;
end)()
