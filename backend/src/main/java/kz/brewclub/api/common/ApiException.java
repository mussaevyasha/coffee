package kz.brewclub.api.common;

public class ApiException extends RuntimeException {

    private final ErrorCode code;
    private final Object[] args;

    public ApiException(ErrorCode code) {
        this(code, (Object[]) null);
    }

    public ApiException(ErrorCode code, Object... args) {
        super(code.name());
        this.code = code;
        this.args = args;
    }

    public ErrorCode getCode() {
        return code;
    }

    public Object[] getArgs() {
        return args;
    }
}
