-- Data-only, bounded save encoding. No load(), loadstring() or executed Lua.
local M={}
local function enc(v,depth)
  assert(depth<64,"save nesting")
  local t=type(v)
  if t=="string" then return "s"..#v..":"..v
  elseif t=="number" then assert(v==v and math.abs(v)<math.huge); return "n"..tostring(v)..";"
  elseif t=="boolean" then return v and "b1" or "b0"
  elseif t=="table" then
    local data,n={},0
    for k,x in pairs(v) do
      assert(type(k)=="number" or type(k)=="string")
      n=n+1; data[#data+1]=enc(k,depth+1); data[#data+1]=enc(x,depth+1)
    end
    return "t"..n..":"..table.concat(data)
  end
  error("unsupported save type")
end
function M.encode(v) return "DF2:1:"..enc(v,0) end
function M.decode(s)
  if type(s)~="string" or #s>2000000 or s:sub(1,6)~="DF2:1:" then return nil end
  local pos=7
  local function num(delim)
    local p=assert(s:find(delim,pos,true))
    local v=assert(tonumber(s:sub(pos,p-1))); pos=p+1
    assert(v==v and math.abs(v)<math.huge)
    return v
  end
  local function dec(depth)
    assert(depth<64 and pos<=#s)
    local tag=s:sub(pos,pos); pos=pos+1
    if tag=="b" then
      local c=s:sub(pos,pos); pos=pos+1; assert(c=="0" or c=="1"); return c=="1"
    elseif tag=="n" then return num(";")
    elseif tag=="s" then
      local n=num(":"); assert(n>=0 and n%1==0 and pos+n-1<=#s)
      local v=s:sub(pos,pos+n-1); pos=pos+n; return v
    elseif tag=="t" then
      local n=num(":"); assert(n>=0 and n%1==0 and n<=10000)
      local t={}
      for i=1,n do
        local k=dec(depth+1); assert(type(k)=="string" or type(k)=="number")
        t[k]=dec(depth+1)
      end
      return t
    end
    error("bad save tag")
  end
  local ok,value=pcall(dec,0)
  if ok and pos==#s+1 then return value end
end
return M
