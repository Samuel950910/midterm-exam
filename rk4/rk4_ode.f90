! 用四階隆巨-庫塔法（RK4）求解二階、三階、四階常微分方程式，並與解析解比對驗算
! 編譯：gfortran -Wall -Wextra -o rk4_ode rk4_ode.f90
! 執行：./rk4_ode
!
! 【來源說明】本程式中的 rk4_step 副程式由 AI 自行撰寫，並非 Numerical Recipes 官方原始碼，
!   也沒有呼叫任何 Numerical Recipes 程式庫（只用 gfortran 編譯這一個檔案）。
!   演算法：古典四階隆巨-庫塔法，與 W. H. Press, S. A. Teukolsky, W. T. Vetterling, B. P. Flannery,
!   Numerical Recipes in Fortran 77, 2nd ed., Cambridge University Press, 1992,
!   §16.1 Runge-Kutta Method 的 rk4 相同（同樣的 k1~k4 與 1/6 加權）。
!   與官方 Fortran 77 版的差異：官方介面為 rk4(y,dydx,n,x,h,yout,derivs)、單精度 REAL；
!   本程式為 rk4_step(x, y, h, show)、雙精度 real(8)，k1 在副程式內計算，結果直接覆寫 y，
!   方程式由模組內的 deriv 提供（不以引數傳入），另可印出第 1 步的 k1~k4。
!
! 做法：n 階方程式令 y1 = y, y2 = y', ..., yn = y^(n-1)，改寫成 n 個一階方程式組 Y' = F(x, Y)，
!       再用 RK4 一步一步往前推：
!         k1 = F(x,       Y)
!         k2 = F(x + h/2, Y + h/2*k1)
!         k3 = F(x + h/2, Y + h/2*k2)
!         k4 = F(x + h,   Y + h*k3)
!         Y(x+h) = Y + h/6*(k1 + 2k2 + 2k3 + k4)
module odes
  implicit none
  integer :: prob = 2          ! 目前要解的題目：2、3、4 代表二階、三階、四階
contains

  ! 方程式組 Y' = F(x, Y)
  subroutine deriv(x, y, dy)
    real(8), intent(in)  :: x, y(:)
    real(8), intent(out) :: dy(:)
    select case (prob)
    case (2)   ! y'' + 3y' + 2y = 4x + 6
      dy(1) = y(2)
      dy(2) = 4d0*x + 6d0 - 3d0*y(2) - 2d0*y(1)
    case (3)   ! y''' + y'' + 4y' + 4y = 0
      dy(1) = y(2)
      dy(2) = y(3)
      dy(3) = -y(3) - 4d0*y(2) - 4d0*y(1)
    case (4)   ! y'''' + 5y'' + 4y = 8
      dy(1) = y(2)
      dy(2) = y(3)
      dy(3) = y(4)
      dy(4) = 8d0 - 5d0*y(3) - 4d0*y(1)
    end select
  end subroutine deriv

  ! 解析解（用來驗算）
  real(8) function exact(x)
    real(8), intent(in) :: x
    select case (prob)
    case (2); exact = -exp(-x) + 2d0*exp(-2d0*x) + 2d0*x
    case (3); exact = 0.8d0*exp(-x) + 0.2d0*cos(2d0*x) + 0.4d0*sin(2d0*x)
    case (4); exact = cos(x) + cos(2d0*x) + 2d0
    case default; exact = 0d0
    end select
  end function exact

  ! 初始條件 Y(0)
  subroutine initial(y)
    real(8), intent(out) :: y(:)
    select case (prob)
    case (2); y = [1d0, -1d0]                 ! y(0)=1, y'(0)=-1
    case (3); y = [1d0, 0d0, 0d0]             ! y(0)=1, y'(0)=0, y''(0)=0
    case (4); y = [4d0, 0d0, -5d0, 0d0]       ! y(0)=4, y'(0)=0, y''(0)=-5, y'''(0)=0
    end select
  end subroutine initial

  ! RK4 走一步：由 (x, y) 算出 x+h 的 y；show=.true. 時印出 k1~k4
  subroutine rk4_step(x, y, h, show)
    real(8), intent(in)    :: x, h
    real(8), intent(inout) :: y(:)
    logical, intent(in)    :: show
    real(8), dimension(size(y)) :: k1, k2, k3, k4
    call deriv(x,           y,             k1)
    call deriv(x + h/2d0,   y + h/2d0*k1,  k2)
    call deriv(x + h/2d0,   y + h/2d0*k2,  k3)
    call deriv(x + h,       y + h*k3,      k4)
    if (show) then
      write(*,'(A,4F13.8)') '    k1 = ', k1
      write(*,'(A,4F13.8)') '    k2 = ', k2
      write(*,'(A,4F13.8)') '    k3 = ', k3
      write(*,'(A,4F13.8)') '    k4 = ', k4
    end if
    y = y + h/6d0*(k1 + 2d0*k2 + 2d0*k3 + k4)
  end subroutine rk4_step

  ! 從 x=0 積分到 x=xend，回傳 x=xend 時 y 的誤差
  real(8) function solve(n, h, xend, table)
    integer, intent(in) :: n
    real(8), intent(in) :: h, xend
    logical, intent(in) :: table
    real(8) :: y(n), x
    integer :: i, nstep
    nstep = nint(xend / h)
    call initial(y)
    x = 0d0
    if (table) then
      write(*,'(A)') '      x        RK4 y(x)        解析解 y(x)      |誤差|'
      write(*,'(F8.2,2F17.10,ES12.3)') x, y(1), exact(x), abs(y(1) - exact(x))
    end if
    do i = 1, nstep
      if (table .and. i == 1) write(*,'(A)') '  （第 1 步 x=0 → x=h 的 k 值，依序對應 y, y'', y'''', ...）'
      call rk4_step(x, y, h, table .and. i == 1)
      x = i * h
      if (table .and. mod(i, 2) == 0) &
        write(*,'(F8.2,2F17.10,ES12.3)') x, y(1), exact(x), abs(y(1) - exact(x))
    end do
    solve = abs(y(1) - exact(xend))
  end function solve

end module odes

program rk4_ode
  use odes
  implicit none
  character(len=60) :: title(2:4)
  character(len=60) :: init(2:4)
  character(len=60) :: sol(2:4)
  real(8) :: e1, e2, e3, e4, dummy
  integer :: n

  title(2) = "y'' + 3y' + 2y = 4x + 6"
  init(2)  = "y(0)=1, y'(0)=-1"
  sol(2)   = "y = -e^(-x) + 2e^(-2x) + 2x"
  title(3) = "y''' + y'' + 4y' + 4y = 0"
  init(3)  = "y(0)=1, y'(0)=0, y''(0)=0"
  sol(3)   = "y = 0.8e^(-x) + 0.2cos(2x) + 0.4sin(2x)"
  title(4) = "y'''' + 5y'' + 4y = 8"
  init(4)  = "y(0)=4, y'(0)=0, y''(0)=-5, y'''(0)=0"
  sol(4)   = "y = cos(x) + cos(2x) + 2"

  do n = 2, 4
    prob = n
    write(*,'(/A,I1,A)') '========== ', n, ' 階常微分方程式 =========='
    write(*,'(A,A)') '方程式：', trim(title(n))
    write(*,'(A,A)') '初始條件：', trim(init(n))
    write(*,'(A,A)') '解析解：', trim(sol(n))
    write(*,'(A,I1,A)') '改寫成 ', n, ' 個一階方程式，步長 h = 0.1，從 x = 0 算到 x = 2'
    dummy = solve(n, 0.1d0, 2d0, .true.)
    ! 收斂檢查：步長減半，RK4 誤差應約變為 1/16
    e1 = solve(n, 0.2d0,  2d0, .false.)
    e2 = solve(n, 0.1d0,  2d0, .false.)
    e3 = solve(n, 0.05d0, 2d0, .false.)
    e4 = solve(n, 0.025d0, 2d0, .false.)
    write(*,'(A)') '  收斂檢查（x = 2 的誤差）：'
    write(*,'(A,ES12.3)') '    h = 0.2  ：', e1
    write(*,'(A,ES12.3,A,F7.2)') '    h = 0.1  ：', e2, '   誤差比 = ', e1/e2
    write(*,'(A,ES12.3,A,F7.2)') '    h = 0.05 ：', e3, '   誤差比 = ', e2/e3
    write(*,'(A,ES12.3,A,F7.2)') '    h = 0.025：', e4, '   誤差比 = ', e3/e4
    write(*,'(A)') '    （四階方法：步長減半，誤差比應接近 2^4 = 16）'
  end do
end program rk4_ode
