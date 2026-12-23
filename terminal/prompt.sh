# Prompt Óptica para Bash. Warp usa el suyo y no lo necesita; Konsole sí, aunque
# se haya abierto desde Warp y herede su TERM_PROGRAM.
if [ -n "$PS1" ] && { [ -n "$KONSOLE_VERSION" ] || [ "$TERM_PROGRAM" != WarpTerminal ]; }; then
    __optica_prompt() {
        local code=$? branch=
        # HEAD suelto (rebase, etiqueta): se muestra el commit corto
        branch=$(git symbolic-ref --short -q HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null)
        __optica_git=${branch:+ ($branch)}
        __optica_err=
        [ $code -ne 0 ] && __optica_err=" [error $code]"
        return $code   # otros comandos del prompt siguen viendo el código original
    }
    case ";${PROMPT_COMMAND[*]};" in
        *__optica_prompt*) ;;
        *) PROMPT_COMMAND="__optica_prompt${PROMPT_COMMAND:+;$PROMPT_COMMAND}" ;;
    esac
    # por SSH se ve usuario@equipo, para no confundir máquinas
    __optica_host=${SSH_CONNECTION:+'\[\e[33m\]\u@\h '}
    # el nombre de la rama va como variable: Bash no ejecuta lo que contenga
    PS1='\[\e]0;\w\a\]\[\e[31m\]┌ '"$__optica_host"'\[\e[1;37m\]\w\[\e[0;36m\]${__optica_git}\[\e[1;31m\]${__optica_err}\n\[\e[0;31m\]└ >_\[\e[0m\] '
fi
