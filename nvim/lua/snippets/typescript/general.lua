-- Regular

local function iso_date()
	return os.date("%Y-%m-%dT%TZ")
end

local regular = {
	s("now", fmt([["{date}"]], { date = iso_date() })),
	s({
		trig = "clog",
		name = "Console.log",
		dscr = "A simple console log",
		condition = conds.line_begin,
	}, fmt("console.log({})", { i(0, "data") })),
	s("ec", fmt([[export const {} = {}]], { i(1), i(2) })),
	s("c", fmt([[const {} = {}]], { i(1), i(2) })),
	s("atom", fmt([[const {}Atom = atom({})]], { i(1), i(2) })),
	s("eatom", fmt([[export const {}Atom = atom({})]], { i(1), i(2) })),
	s(
		"type",
		fmt(
			[[
type {} = {{
  {}
}}
      ]],
			{ i(1, "T"), i(2) }
		)
	),
	s(
		{ trig = "fn", condition = conds.line_begin },
		fmt(
			[[
function {name}() {{
  {content}
}}
  ]],
			{ name = i(1), content = i(2) }
		)
	),
	s(
		{ trig = "efn", condition = conds.line_begin },
		fmt(
			[[
export function {}() {{
  {}
}}
  ]],
			{ i(1), i(2) }
		)
	),
	s(
		{ trig = "afn", condition = conds.line_begin },
		fmt(
			[[
async function {}() {{
  {}
}}
  ]],
			{ i(1), i(2) }
		)
	),
	s(
		{ trig = "eafn", condition = conds.line_begin },
		fmt(
			[[
export async function {}() {{
  {}
}}
  ]],
			{ i(1), i(2) }
		)
	),
}

-- Auto

local auto = {}

return regular, auto
