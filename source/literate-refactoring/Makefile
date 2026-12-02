pages := doc/index.html doc/project-hierarchy.html doc/sourcecode-call-tree.html
style := doc/style.css
dependencies := ./source/License.lit ./source/Documentation\ templates.lit ./source/Documentation\ CSS.lit ./source/Documentation\ HTML.lit

all: $(pages) $(style)

doc/style.css: ./source/Documentation\ CSS.lit $(dependencies)
	@./lit.sh "$<"

doc/index.html: ./source/About.lit $(dependencies)
	@./lit.sh "$<"

doc/project-hierarchy.html: ./source/Euphoria's\ files\ hierarchy.lit $(dependencies)
	@./lit.sh "$<"

doc/sourcecode-call-tree.html: ./source/Euphoria's\ call\ tree.lit $(dependencies)
	@./lit.sh "$<"